-- lua/plugins/csv.lua
-- Édition de CSV / TSV : affichage en colonnes (csvview) + tri et colonnes (util.csv)

-- Groupes dont on emprunte la couleur au thème actif, par ordre de préférence
local sources = {
    'Keyword',
    '@variable.parameter',
    'String',
    'Function',
    'Type',
    'Constant',
    'Special',
    'PreProc',
    'Statement',
    'Identifier',
    'DiagnosticError',
    'DiagnosticWarn',
    'DiagnosticInfo',
    'DiagnosticHint',
    'DiagnosticOk',
}

local function color(group, attr)
    return vim.api.nvim_get_hl(0, { name = group, link = false })[attr]
end

-- Jusqu'à 6 couleurs distinctes, sans celles du texte normal et des commentaires
local function theme_palette()
    local seen = {}
    for _, group in ipairs { 'Normal', 'Comment' } do
        seen[color(group, 'fg') or ''] = true
    end

    local palette = {}
    for _, group in ipairs(sources) do
        local fg = color(group, 'fg')
        if fg and not seen[fg] then
            seen[fg] = true
            palette[#palette + 1] = fg
            if #palette == 6 then
                break
            end
        end
    end
    return palette
end

local function set_highlights()
    local palette = theme_palette()
    if #palette > 0 then
        for i = 0, 8 do
            vim.api.nvim_set_hl(0, 'CsvViewCol' .. i, { fg = palette[i % #palette + 1] })
        end
    end
    vim.api.nvim_set_hl(0, 'CsvViewHeaderLine', { bg = color('CursorLine', 'bg'), bold = true })
    vim.api.nvim_set_hl(0, 'CsvViewDelimiter', { link = 'Comment' })
end

local function setup_buffer(buf)
    -- TSV : <Tab> doit insérer une vraie tabulation, et pas de « » » à l'écran
    if vim.bo[buf].filetype == 'tsv' then
        vim.bo[buf].expandtab = false
        vim.wo[0][0].list = false
    end
    vim.b[buf].miniindentscope_disable = true

    local function map(lhs, rhs, desc)
        vim.keymap.set('n', '<leader>v' .. lhs, rhs, { buffer = buf, desc = 'CSV: ' .. desc })
    end
    local function edit(fn, arg)
        return function()
            require('util.csv')[fn](arg)
        end
    end

    map('v', '<cmd>CsvViewToggle<cr>', 'Affichage en colonnes on/off')
    map('?', '<cmd>CsvViewInfo<cr>', 'Infos (séparateur, en-tête)')
    map('s', edit('sort', false), 'Trier croissant sur la colonne')
    map('S', edit('sort', true), 'Trier décroissant sur la colonne')
    map('a', edit('insert_column', 1), 'Ajouter une colonne après')
    map('i', edit('insert_column', 0), 'Ajouter une colonne avant')
    map('d', edit 'delete_column', 'Supprimer la colonne')
    map('h', edit('move_column', -1), 'Déplacer la colonne à gauche')
    map('l', edit('move_column', 1), 'Déplacer la colonne à droite')
end

return {
    {
        'hat0uma/csvview.nvim',
        cmd = { 'CsvViewEnable', 'CsvViewDisable', 'CsvViewToggle', 'CsvViewInfo' },
        init = function()
            -- Calculé une fois le thème chargé, puis à chaque `:colorscheme`
            vim.api.nvim_create_autocmd({ 'VimEnter', 'ColorScheme' }, {
                group = vim.api.nvim_create_augroup('user-csv-colors', { clear = true }),
                callback = function()
                    vim.schedule(set_highlights) -- après les réglages du thème
                end,
            })

            vim.api.nvim_create_autocmd('FileType', {
                group = vim.api.nvim_create_augroup('user-csv', { clear = true }),
                pattern = { 'csv', 'tsv' },
                callback = function(ev)
                    setup_buffer(ev.buf)
                    vim.schedule(function()
                        if not vim.api.nvim_buf_is_valid(ev.buf) then
                            return
                        end
                        vim.api.nvim_buf_call(ev.buf, function()
                            local csvview = require 'csvview' -- charge le plugin
                            if not csvview.is_enabled(ev.buf) then
                                csvview.enable(ev.buf)
                            end
                        end)
                    end)
                end,
            })
        end,
        opts = {
            parser = {
                comments = { '#' },
                delimiter = {
                    -- csv = false : détection automatique (`,` ou `;` selon le fichier)
                    ft = { csv = false, tsv = '\t' },
                    fallbacks = { ',', ';', '\t', '|' },
                },
            },
            view = {
                display_mode = 'border',
                -- Première colonne figée lors du défilement horizontal
                sticky_columns = { enabled = true, count = 1 },
            },
            keymaps = {
                -- Cellule comme text object : cif, dif, yaf, vif
                textobject_field_inner = { 'if', mode = { 'o', 'x' } },
                textobject_field_outer = { 'af', mode = { 'o', 'x' } },
                -- Navigation façon tableur
                jump_next_field_end = { '<Tab>', mode = { 'n', 'x' } },
                jump_prev_field_end = { '<S-Tab>', mode = { 'n', 'x' } },
                jump_next_row = { '<CR>', mode = { 'n', 'x' } },
                jump_prev_row = { '<S-CR>', mode = { 'n', 'x' } },
            },
        },
    },
}
