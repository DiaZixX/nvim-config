-- lua/plugins/csv.lua
-- Édition de CSV / TSV : affichage en colonnes (csvview) + tri et colonnes (util.csv)

-- Palette monokai-pro (filtre « pro ») : deux colonnes voisines diffèrent toujours
local palette = { '#ff6188', '#fc9867', '#ffd866', '#a9dc76', '#78dce8', '#ab9df2' }

local function set_highlights()
    for i = 0, 8 do
        vim.api.nvim_set_hl(0, 'CsvViewCol' .. i, { fg = palette[i % #palette + 1] })
    end
    vim.api.nvim_set_hl(0, 'CsvViewHeaderLine', { bg = '#403e41', bold = true })
    vim.api.nvim_set_hl(0, 'CsvViewDelimiter', { fg = '#5b595c' })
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
            set_highlights()
            -- `:colorscheme` efface les groupes : on les redéfinit
            vim.api.nvim_create_autocmd('ColorScheme', {
                group = vim.api.nvim_create_augroup('user-csv-colors', { clear = true }),
                callback = set_highlights,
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
