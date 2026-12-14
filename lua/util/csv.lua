-- lua/util/csv.lua
-- Tri et manipulation de colonnes, absents de csvview.
-- Réutilise son parseur : les champs entre guillemets (même multilignes) restent intacts.

local M = {}

local function warn(msg)
    vim.notify('CSV : ' .. msg, vim.log.levels.WARN)
end

-- Lit tout le buffer en une liste de blocs (enregistrements, commentaires, lignes vides)
local function read()
    local buf = vim.api.nvim_get_current_buf()
    local view = require('csvview.view').get(buf)
    if not view then
        warn "active d'abord l'affichage en colonnes (<leader>vv)"
        return
    end
    local cursor = require('csvview.util').get_cursor(buf)
    local info = vim.b[buf].csvview_info
    local parser = require('csvview.parser'):new(buf, view.opts, info.quote_char.text, info.delimiter.text)
    local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)

    local blocks, lnum = {}, 1
    while lnum <= #lines do
        local is_comment, fields, last, terminated = parser:parse_line(lnum)
        if terminated == false then
            warn('guillemet non fermé ligne ' .. lnum .. ', rien n’a été modifié')
            return
        end
        local block = { lnum = lnum, raw = vim.list_slice(lines, lnum, last) }
        if not is_comment and #fields > 0 then
            block.fields = vim.tbl_map(function(f)
                return type(f.text) == 'table' and table.concat(f.text, '\n') or f.text
            end, fields)
        end
        blocks[#blocks + 1] = block
        lnum = last + 1
    end

    return {
        buf = buf,
        blocks = blocks,
        delimiter = info.delimiter.text,
        quote = info.quote_char.text,
        header = view.header_lnum,
        no_header = view.opts.view.header_lnum == false,
        column = cursor.kind == 'field' and cursor.pos[2] or nil,
    }
end

-- Réécrit le buffer en une seule modification (un seul `u` pour annuler)
local function write(csv, blocks)
    local lines = {}
    for _, block in ipairs(blocks) do
        if block.changed then
            local text = table.concat(block.fields, csv.delimiter)
            vim.list_extend(lines, vim.split(text, '\n', { plain = true }))
        else
            vim.list_extend(lines, block.raw)
        end
    end
    local view = vim.fn.winsaveview()
    vim.api.nvim_buf_set_lines(csv.buf, 0, -1, false, lines)
    vim.fn.winrestview(view)
end

-- Place le curseur sur la colonne `column` de la ligne courante
local function goto_column(csv, column)
    local line = vim.api.nvim_get_current_line()
    local quoted, col, pos = false, 1, 0
    while col < column and pos < #line do
        pos = pos + 1
        local char = line:sub(pos, pos)
        if char == csv.quote then
            quoted = not quoted
        elseif char == csv.delimiter and not quoted then
            col = col + 1
        end
    end
    vim.api.nvim_win_set_cursor(0, { vim.fn.line '.', pos })
end

local function sort_key(field, csv)
    local text = vim.trim(field or '')
    local q = csv.quote
    if #text >= 2 and text:sub(1, 1) == q and text:sub(-1) == q then
        text = text:sub(2, -2)
    end
    local number = text
    if csv.delimiter ~= ',' then
        number = number:gsub(',', '.') -- décimales à la française
    end
    number = tonumber(number)
    if number ~= number then -- "nan" casserait table.sort
        number = nil
    end
    return text, number
end

-- Dernière ligne à ne pas trier. La détection de csvview peut rater un en-tête :
-- par défaut on garde donc le premier enregistrement en place.
local function header_end(csv)
    if csv.no_header then
        return 0
    end
    for _, block in ipairs(csv.blocks) do
        if block.fields and (not csv.header or block.lnum >= csv.header) then
            return block.lnum
        end
    end
    return 0
end

--- Trie les lignes de données sur la colonne du curseur. L'en-tête, les
--- commentaires et les lignes vides ne bougent pas ; les cellules vides vont à la fin.
--- Fichier sans en-tête : `:CsvViewDisable` puis `:CsvViewEnable header_lnum=false`.
---@param descending boolean
function M.sort(descending)
    local csv = read()
    if not csv then
        return
    end
    if not csv.column then
        return warn 'place le curseur sur une cellule'
    end

    local rows, slots, numeric = {}, {}, true
    local first = header_end(csv)
    for i, block in ipairs(csv.blocks) do
        if block.fields and block.lnum > first then
            local text, number = sort_key(block.fields[csv.column], csv)
            rows[#rows + 1] = { block = block, text = text, number = number, index = i }
            slots[#slots + 1] = i
            if text ~= '' and not number then
                numeric = false
            end
        end
    end

    table.sort(rows, function(a, b)
        if (a.text == '') ~= (b.text == '') then
            return b.text == ''
        end
        local x, y
        if numeric then
            x, y = a.number, b.number
        else
            x, y = a.text:lower(), b.text:lower()
        end
        if x == y then
            return a.index < b.index
        end
        if descending then
            return x > y
        end
        return x < y
    end)

    local blocks = vim.list_slice(csv.blocks)
    for i, slot in ipairs(slots) do
        blocks[slot] = rows[i].block
    end
    write(csv, blocks)
end

-- Applique `change(fields, column)` à chaque enregistrement
local function edit_columns(change, target_offset)
    local csv = read()
    if not csv then
        return
    end
    if not csv.column then
        return warn 'place le curseur sur une cellule'
    end
    for _, block in ipairs(csv.blocks) do
        if block.fields and change(block.fields, csv.column) then
            block.changed = true
        end
    end
    write(csv, csv.blocks)
    goto_column(csv, math.max(1, csv.column + target_offset))
end

---@param offset 0|1  0 : avant la colonne courante, 1 : après
function M.insert_column(offset)
    edit_columns(function(fields, column)
        local at = column + offset
        if #fields >= at - 1 then
            table.insert(fields, at, '')
            return true
        end
    end, offset)
end

function M.delete_column()
    edit_columns(function(fields, column)
        if column <= #fields then
            table.remove(fields, column)
            return true
        end
    end, 0)
end

---@param direction -1|1
function M.move_column(direction)
    local csv = read()
    if not csv or not csv.column then
        return
    end
    local count = 0
    for _, block in ipairs(csv.blocks) do
        count = math.max(count, block.fields and #block.fields or 0)
    end
    local target = csv.column + direction
    if target < 1 or target > count then
        return
    end
    edit_columns(function(fields, column)
        if #fields < math.min(column, target) then
            return false
        end
        while #fields < math.max(column, target) do
            fields[#fields + 1] = ''
        end
        fields[column], fields[target] = fields[target], fields[column]
        return true
    end, direction)
end

return M
