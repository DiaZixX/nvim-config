-- lua/plugins/which-key.lua
-- Plugin to show pending keybinds and help discover shortcuts

return {
    {
        'folke/which-key.nvim',
        event = 'VimEnter', -- load after Vim enters
        opts = {
            delay = 0,
            -- `s` est mappé sur <Nop> par mini.surround : le déclencheur doit être explicite
            triggers = {
                { '<auto>', mode = 'nxso' },
                { 's', mode = { 'n', 'x' } },
            },
            icons = {
                mappings = vim.g.have_nerd_font,
                keys = vim.g.have_nerd_font and {} or {
                    Up = '<Up> ',
                    Down = '<Down> ',
                    Left = '<Left> ',
                    Right = '<Right> ',
                    C = '<C-…> ',
                    M = '<M-…> ',
                    D = '<D-…> ',
                    S = '<S-…> ',
                    CR = '<CR> ',
                    Esc = '<Esc> ',
                    ScrollWheelDown = '<ScrollWheelDown> ',
                    ScrollWheelUp = '<ScrollWheelUp> ',
                    NL = '<NL> ',
                    BS = '<BS> ',
                    Space = '<Space> ',
                    Tab = '<Tab> ',
                    F1 = '<F1>',
                    F2 = '<F2>',
                    F3 = '<F3>',
                    F4 = '<F4>',
                    F5 = '<F5>',
                    F6 = '<F6>',
                    F7 = '<F7>',
                    F8 = '<F8>',
                    F9 = '<F9>',
                    F10 = '<F10>',
                    F11 = '<F11>',
                    F12 = '<F12>',
                },
            },

            spec = {
                -- Leader groups
                { '<leader>b', group = '[B]uffer' },
                { '<leader>c', group = '[C]ode & [C]omments', mode = { 'n', 'x' } },
                { '<leader>d', group = '[D]ebug / [D]ocument', mode = { 'n', 'x' } },
                { '<leader>D', group = '[D]evcontainer' },
                { '<leader>g', group = '[G]it', mode = { 'n', 'x' } },
                { '<leader>gc', group = 'Git [C]onflit' },
                { '<leader>gd', group = '[D]iffview', mode = { 'n', 'x' } },
                { '<leader>h', group = 'Git [H]unk', mode = { 'n', 'x' } },
                { '<leader>k', group = 'Rust' },
                { '<leader>l', group = '[L]aTeX (VimTeX)', mode = { 'n', 'x' } },
                { '<leader>m', group = '[M]essages' },
                { '<leader>n', group = '[N]eogen' },
                { '<leader>r', group = '[R]ename & [R]eplace', mode = { 'n', 'x' } },
                { '<leader>R', group = '[R]emote (sshfs + LSP)' },
                { '<leader>s', group = '[S]earch' },
                { '<leader>t', group = '[T]oggle' },
                { '<leader>v', group = 'CS[V]' },
                { '<leader>w', group = '[W]orkspace' },
                -- Surround (mini.surround, préfixe 's')
                { 'sa', desc = '[S]urround [A]dd', mode = { 'n', 'x' } },
                { 'sd', desc = '[S]urround [D]elete' },
                { 'sr', desc = '[S]urround [R]eplace' },
                { 'sf', desc = '[S]urround [F]ind →' },
                { 'sF', desc = '[S]urround [F]ind ←' },
                { 'sh', desc = '[S]urround [H]ighlight' },
            },
        },
    },
}
