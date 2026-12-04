-- lua/plugins/neo-tree.lua
-- Neo-tree file explorer plugin

return {
    {
        'nvim-neo-tree/neo-tree.nvim',
        branch = 'v3.x',
        dependencies = {
            'nvim-lua/plenary.nvim',
            'nvim-tree/nvim-web-devicons', -- recommended for icons
            'MunifTanjim/nui.nvim',
        },
        cmd = 'Neotree', -- lazy-load on command
        keys = {
            { '\\', ':Neotree toggle<CR>', desc = 'NeoTree Toggle', silent = true },
            { '<leader>o', '<cmd>Neotree focus<cr>', desc = 'Focus Neo-tree' },
            { '<leader>gs', '<cmd>Neotree float git_status<cr>', desc = '[G]it [S]tatus' },
        },
        config = function()
            require('neo-tree').setup {
                close_if_last_window = true,
                filesystem = {
                    filtered_items = {
                        hide_dotfiles = false,
                        hide_gitignored = true,
                        never_show = { '.git' },
                    },
                    follow_current_file = {
                        enabled = true, -- always focus the current file
                        leave_dirs_open = true, -- keep directories open when switching files
                    },
                    hijack_netrw_behavior = 'open_default', -- replace netrw on open
                },
                buffers = {
                    follow_current_file = {
                        enabled = true, -- focus the current buffer
                    },
                    group_empty_dirs = true, -- group empty directories in buffer list
                },
                window = {
                    width = 32,
                    mappings = {
                        ['<cr>'] = 'open', -- Enter -> open file in buffer
                        ['t'] = 'open_tabnew', -- t -> open file in new tab
                        ['hs'] = 'open_split', -- s -> horizontal split
                        ['vs'] = 'open_vsplit', -- v -> vertical split
                        ['s'] = 'none',
                        ['v'] = 'none',
                    },
                },
            }
        end,
    },
}
