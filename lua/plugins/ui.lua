-- lua/plugins/ui.lua
-- UI-related plugins (statusline, bufferline, icons, etc.)

return {
    -- ===== nvim-web-devicons =====
    {
        'nvim-tree/nvim-web-devicons',
        lazy = false, -- charge au démarrage, les autres plugins en dépendent
        priority = 900,
        config = function()
            require('nvim-web-devicons').setup {
                color_icons = true, -- couleurs différentes par icône
                default = true, -- icône par défaut si aucune trouvée
                strict = true, -- match exact sur l'extension
            }
        end,
    },

    -- ===== bufferline =====
    {
        'akinsho/bufferline.nvim',
        version = '*',
        dependencies = { 'nvim-tree/nvim-web-devicons' },
        config = function()
            require('bufferline').setup {
                options = {
                    mode = 'buffers',
                    numbers = 'ordinal', -- le chiffre à taper après <leader>b
                    separator_style = 'slope', -- slope | slant
                    themable = true,
                    show_buffer_close_icons = false,
                    show_close_icon = false,
                    indicator = {
                        style = 'underline', -- underline indicator
                    },

                    -- Diagnostics
                    diagnostics = 'nvim_lsp',
                    diagnostics_indicator = function(_, _, diagnostics_dict, _)
                        local s = ' '
                        for e, n in pairs(diagnostics_dict) do
                            local sym = e == 'error' and ' ' or (e == 'warning' and ' ' or ' ')
                            s = s .. n .. sym
                        end
                        return s
                    end,

                    -- Sidebar offsets (for Neo-tree)
                    offsets = {
                        {
                            filetype = 'neo-tree',
                            text = 'File Explorer',
                            highlight = 'Directory',
                            separator = true,
                        },
                    },

                    -- Naming & sorting
                    truncate_names = true,
                    max_name_length = 18,
                    max_prefix_length = 10,
                    tab_size = 15,
                    sort_by = 'insert_after_current',
                    diagnostics_update_in_insert = false,
                    color_icons = true,
                    always_show_bufferline = true,

                    -- Enable reordering and pinning
                    move_wraps_at_end = true,
                    persist_buffer_sort = true,
                },
            }

            -- Keymaps (Kickstart style)
            local map = vim.keymap.set
            map('n', '<S-h>', '<Cmd>BufferLineCyclePrev<CR>', { desc = 'Buffer précédent' })
            map('n', '<S-l>', '<Cmd>BufferLineCycleNext<CR>', { desc = 'Buffer suivant' })
            map('n', '<leader>bo', '<Cmd>BufferLineCloseOthers<CR>', { desc = '[B]uffer close [O]thers' })
            map('n', '<leader>bp', '<Cmd>BufferLinePick<CR>', { desc = '[B]uffer [P]ick' })
            map('n', '<leader>bc', '<Cmd>BufferLinePickClose<CR>', { desc = '[B]uffer [C]lose (pick)' })
            map('n', '<leader>bn', '<Cmd>BufferLineCycleNext<CR>', { desc = '[B]uffer [N]ext' })
            map('n', '<leader>bb', '<Cmd>BufferLineCyclePrev<CR>', { desc = '[B]uffer [B]ack' })
            map('n', '<leader>b>', '<Cmd>BufferLineMoveNext<CR>', { desc = '[B]uffer Move [>] Right' })
            map('n', '<leader>b<', '<Cmd>BufferLineMovePrev<CR>', { desc = '[B]uffer Move [<] Left' })
            map('n', '<leader>bf', '<Cmd>BufferLineTogglePin<CR>', { desc = '[B]uffer Toggle [F]ix (Pin)' })
            for i = 1, 9 do
                map('n', '<leader>b' .. i, '<Cmd>BufferLineGoToBuffer ' .. i .. '<CR>', { desc = '[B]uffer go to [' .. i .. ']' })
            end
            -- mini.bufremove ferme le buffer sans toucher aux splits
            map('n', '<leader>bd', function()
                require('mini.bufremove').delete()
            end, { desc = '[B]uffer [D]elete current' })
        end,
    },
}
