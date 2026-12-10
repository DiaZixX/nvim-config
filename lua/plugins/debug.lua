-- lua/plugins/debug.lua
-- DAP configuration for Python, C/C++ with UI and keymaps

return {
    {
        'mfussenegger/nvim-dap',
        dependencies = {
            'rcarriga/nvim-dap-ui',
            'nvim-neotest/nvim-nio', -- requis par nvim-dap-ui
            'mason-org/mason.nvim',
            'jay-babu/mason-nvim-dap.nvim',
        },
        keys = {
            {
                '<F5>',
                function()
                    require('dap').continue()
                end,
                desc = 'Debug: Start/Continue',
            },
            {
                '<F1>',
                function()
                    require('dap').step_into()
                end,
                desc = 'Debug: Step Into',
            },
            {
                '<F2>',
                function()
                    require('dap').step_over()
                end,
                desc = 'Debug: Step Over',
            },
            {
                '<F3>',
                function()
                    require('dap').step_out()
                end,
                desc = 'Debug: Step Out',
            },
            {
                '<leader>db',
                function()
                    require('dap').toggle_breakpoint()
                end,
                desc = 'Debug: Toggle Breakpoint',
            },
            {
                '<leader>dB',
                function()
                    require('dap').set_breakpoint(vim.fn.input 'Breakpoint condition: ')
                end,
                desc = 'Debug: Set Breakpoint',
            },
            {
                '<F7>',
                function()
                    require('dapui').toggle()
                end,
                desc = 'Debug: Toggle UI',
            },
            {
                '<leader>dr',
                function()
                    require('dap').repl.open()
                end,
                desc = 'Debug: Open REPL',
            },
            {
                '<leader>dl',
                function()
                    require('dap').run_last()
                end,
                desc = 'Debug: Run Last',
            },
            {
                '<leader>dt',
                function()
                    require('dap').terminate()
                end,
                desc = 'Debug: Terminate',
            },
            {
                '<leader>de',
                function()
                    require('dapui').eval()
                end,
                mode = { 'n', 'x' },
                desc = 'Debug: Eval expression',
            },
        },
        config = function()
            local dap = require 'dap'
            local dapui = require 'dapui'

            -- Mason-nvim-dap setup
            require('mason-nvim-dap').setup {
                automatic_installation = true,
                ensure_installed = { 'codelldb', 'python' },
                handlers = {}, -- déclare les adapters (codelldb, python...)
            }

            -- DAP UI setup
            dapui.setup {
                icons = { expanded = '▾', collapsed = '▸', current_frame = '*' },
                controls = {
                    icons = {
                        pause = '⏸',
                        play = '▶',
                        step_into = '⏎',
                        step_over = '⏭',
                        step_out = '⏮',
                        step_back = 'b',
                        run_last = '▶▶',
                        terminate = '⏹',
                        disconnect = '⏏',
                    },
                },
            }

            -- Breakpoint icons (with nerd font fallback)
            local breakpoint_icons = vim.g.have_nerd_font
                    and { Breakpoint = '', BreakpointCondition = '', BreakpointRejected = '', LogPoint = '', Stopped = '' }
                or { Breakpoint = '●', BreakpointCondition = '⊜', BreakpointRejected = '⊘', LogPoint = '◆', Stopped = '⭔' }
            for type, icon in pairs(breakpoint_icons) do
                local tp = 'Dap' .. type
                local hl = (type == 'Stopped') and 'DapStop' or 'DapBreak'
                vim.fn.sign_define(tp, { text = icon, texthl = hl, numhl = hl })
            end

            -- Open/close DAP UI automatically
            dap.listeners.after.event_initialized['dapui_config'] = dapui.open
            dap.listeners.before.event_terminated['dapui_config'] = dapui.close
            dap.listeners.before.event_exited['dapui_config'] = dapui.close

            -- Python config
            dap.configurations.python = {
                {
                    type = 'python',
                    request = 'launch',
                    name = 'Launch file',
                    program = '${file}',
                    pythonPath = function()
                        -- venv activé, sinon .venv du projet, sinon python3 du système
                        local venv = vim.env.VIRTUAL_ENV or vim.fs.joinpath(vim.fn.getcwd(), '.venv')
                        local python = vim.fs.joinpath(venv, 'bin', 'python')
                        return vim.fn.executable(python) == 1 and python or vim.fn.exepath 'python3'
                    end,
                },
            }

            -- C/C++ config
            dap.configurations.cpp = {
                {
                    name = 'Launch file',
                    type = 'codelldb',
                    request = 'launch',
                    program = function()
                        return vim.fn.input('Path to executable: ', vim.fn.getcwd() .. '/', 'file')
                    end,
                    cwd = '${workspaceFolder}',
                    stopOnEntry = false,
                    args = {},
                },
            }
            dap.configurations.c = dap.configurations.cpp
        end,
    },
}
