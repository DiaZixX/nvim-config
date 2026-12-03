-- lua/plugins/cmdline.lua
-- Ligne de commande flottante, messages et notifications (noice.nvim)
-- Complétion : native de Neovim (suggestions pendant la frappe), affichée par noice
--   Tab / S-Tab (ou C-n / C-p) : choisir une suggestion
--   C-y : valider la suggestion sans exécuter, C-e : revenir au texte tapé
--   Entrée : exécuter la ligne telle qu'elle est affichée

return {
    {
        'folke/noice.nvim',
        event = 'VeryLazy',
        dependencies = {
            'MunifTanjim/nui.nvim',
            { 'rcarriga/nvim-notify', opts = { stages = 'fade', timeout = 3000, render = 'wrapped-compact' } },
        },
        init = function()
            vim.o.wildmode = 'noselect:lastused,full' -- rien n'est présélectionné
            vim.o.wildoptions = 'pum,fuzzy'
            vim.api.nvim_create_autocmd('CmdlineChanged', {
                group = vim.api.nvim_create_augroup('user-cmdline-completion', { clear = true }),
                pattern = ':',
                callback = function()
                    -- pas pour les commandes shell (:!), parfois très lentes à compléter
                    if not vim.fn.getcmdline():match '^%s*!' then
                        vim.fn.wildtrigger()
                    end
                end,
            })
        end,
        opts = {
            lsp = {
                override = {
                    ['vim.lsp.util.convert_input_to_markdown_lines'] = true,
                    ['vim.lsp.util.stylize_markdown'] = true,
                    ['cmp.entry.get_documentation'] = true,
                },
                progress = { enabled = false }, -- déjà géré par fidget.nvim
                signature = { enabled = false }, -- déjà géré par cmp-nvim-lsp-signature-help
            },
            routes = {
                {
                    -- Messages d'écriture et d'undo/redo : discrets, en bas à droite
                    filter = {
                        event = 'msg_show',
                        any = {
                            { find = '%d+L, %d+B' },
                            { find = '; after #%d+' },
                            { find = '; before #%d+' },
                        },
                    },
                    view = 'mini',
                },
            },
            presets = {
                bottom_search = true, -- / et ? restent en bas
                command_palette = true, -- : au centre en haut, suggestions en dessous
                long_message_to_split = true, -- longs messages dans un split
                lsp_doc_border = true,
            },
        },
        keys = {
            {
                '<leader>mh',
                function()
                    require('noice').cmd 'history'
                end,
                desc = '[M]essages [H]istory',
            },
            {
                '<leader>ml',
                function()
                    require('noice').cmd 'last'
                end,
                desc = '[M]essages [L]ast',
            },
            {
                '<leader>md',
                function()
                    require('noice').cmd 'dismiss'
                end,
                desc = '[M]essages [D]ismiss',
            },
            {
                '<S-Enter>',
                function()
                    require('noice').redirect(vim.fn.getcmdline())
                end,
                mode = 'c',
                desc = 'Sortie de la commande dans une fenêtre',
            },
        },
    },
}
