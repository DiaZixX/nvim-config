-- lua/plugins/lualine.lua
-- Barre de statut, reprise de la configuration LazyVim

return {
    {
        'nvim-lualine/lualine.nvim',
        event = 'VeryLazy',
        dependencies = { 'nvim-tree/nvim-web-devicons' },
        init = function()
            if vim.fn.argc(-1) > 0 then
                vim.o.statusline = ' ' -- barre vide en attendant lualine
            else
                vim.o.laststatus = 0 -- pas de barre sur l'écran d'accueil
            end

            -- Redessine la barre dès le changement de mode. À déclarer ici, avant le
            -- chargement de which-key : son menu (ouvert dès le mode visuel) bloque les
            -- autocommandes suivantes et la barre resterait sur NORMAL
            vim.api.nvim_create_autocmd('ModeChanged', {
                group = vim.api.nvim_create_augroup('user-lualine-mode', { clear = true }),
                callback = function()
                    if package.loaded['lualine'] then
                        require('lualine').refresh { force = true, place = { 'statusline' } }
                        vim.cmd.redrawstatus()
                    end
                end,
            })
        end,
        opts = function()
            local util = require 'util.lualine'
            vim.o.laststatus = 3 -- une seule barre pour tous les splits

            -- Statuts fournis par noice : commande en cours (ex: 2d) et macro (recording @q)
            local function noice_status(kind, group)
                return {
                    function()
                        return require('noice').api.status[kind].get()
                    end,
                    cond = function()
                        return package.loaded['noice'] ~= nil and require('noice').api.status[kind].has()
                    end,
                    color = util.fg(group),
                }
            end

            return {
                options = {
                    theme = util.theme(), -- couleurs selon le mode
                    globalstatus = true,
                },
                sections = {
                    lualine_a = { 'mode' },
                    lualine_b = { util.remote, 'branch' },
                    lualine_c = {
                        util.root_dir(),
                        {
                            'diagnostics',
                            symbols = { error = '\u{f057} ', warn = '\u{f071} ', info = '\u{f05a} ', hint = '\u{f0eb} ' },
                        },
                        { 'filetype', icon_only = true, separator = '', padding = { left = 1, right = 0 } },
                        { util.pretty_path() },
                    },
                    lualine_x = {
                        noice_status('command', 'Statement'),
                        noice_status('mode', 'Constant'),
                        {
                            function()
                                return '\u{f188}  ' .. require('dap').status()
                            end,
                            cond = function()
                                return package.loaded['dap'] ~= nil and require('dap').status() ~= ''
                            end,
                            color = util.fg 'Debug',
                        },
                        {
                            require('lazy.status').updates,
                            cond = require('lazy.status').has_updates,
                            color = util.fg 'Special',
                        },
                        {
                            'diff',
                            symbols = { added = '\u{f0fe} ', modified = '\u{f14b} ', removed = '\u{f146} ' },
                            source = function()
                                local git = vim.b.gitsigns_status_dict
                                if git then
                                    return { added = git.added, modified = git.changed, removed = git.removed }
                                end
                            end,
                        },
                    },
                    lualine_y = {
                        { 'progress', separator = ' ', padding = { left = 1, right = 0 } },
                        { 'location', padding = { left = 0, right = 1 } },
                    },
                    lualine_z = {
                        function()
                            return '\u{f43a} ' .. os.date '%R'
                        end,
                    },
                },
                extensions = { 'neo-tree', 'lazy', 'nvim-dap-ui' },
            }
        end,
    },
}
