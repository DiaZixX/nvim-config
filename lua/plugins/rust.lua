-- lua/plugins/rust.lua
-- Rust : rustaceanvim (rust-analyzer) + crates.nvim (Cargo.toml)
--
-- rustaceanvim démarre lui-même rust-analyzer : ne PAS le configurer aussi
-- via nvim-lspconfig / mason-lspconfig (voir lsp.lua).
--
-- Prérequis : rustup component add rust-analyzer rust-src clippy rustfmt

-- Raccourcis propres aux buffers Rust (préfixe <leader>k)
local function on_attach(_, bufnr)
    local function map(keys, command, desc, mode)
        vim.keymap.set(mode or 'n', keys, function()
            vim.cmd.RustLsp(command)
        end, { buffer = bufnr, desc = 'Rust: ' .. desc })
    end

    -- Remplacent les versions génériques par celles de rust-analyzer
    map('K', { 'hover', 'actions' }, 'Hover (+ actions)')
    map('<leader>ca', 'codeAction', '[C]ode [A]ction', { 'n', 'x' })
    map('J', 'joinLines', 'Joindre les lignes')

    map('<leader>kr', 'runnables', '[R]unnables')
    map('<leader>kt', 'testables', '[T]estables')
    map('<leader>kd', 'debuggables', '[D]ebuggables')
    map('<leader>kl', { 'runnables', bang = true }, 'Relancer le dernier ([L]ast)')

    map('<leader>ke', { 'explainError', 'current' }, "[E]xpliquer l'erreur")
    map('<leader>kD', { 'renderDiagnostic', 'current' }, '[D]iagnostic complet (comme cargo)')
    map('<leader>km', 'expandMacro', 'Développer la [M]acro')
    map('<leader>kp', 'parentModule', 'Module [P]arent')
    map('<leader>kc', 'openCargo', 'Ouvrir [C]argo.toml')
    map('<leader>ko', 'openDocs', '[O]uvrir docs.rs')
    map('<leader>kR', 'reloadWorkspace', '[R]echarger le workspace')
end

return {
    {
        'mrcjkb/rustaceanvim',
        version = '^9', -- la v9 demande Neovim 0.12
        lazy = false, -- le plugin se charge lui-même sur les fichiers Rust
        init = function()
            -- Fonction : évaluée à l'ouverture du premier fichier Rust
            vim.g.rustaceanvim = function()
                return {
                    tools = {
                        -- Tests en arrière-plan : les échecs deviennent des diagnostics
                        test_executor = 'background',
                        float_win_config = { border = 'rounded' },
                    },
                    server = {
                        capabilities = vim.tbl_deep_extend(
                            'force',
                            require('rustaceanvim.config.server').create_client_capabilities(),
                            require('cmp_nvim_lsp').default_capabilities()
                        ),
                        on_attach = on_attach,
                        -- clippy est utilisé à l'enregistrement s'il est installé
                        default_settings = {
                            ['rust-analyzer'] = {
                                cargo = {
                                    -- Repris de ton ancienne config : le code derrière les
                                    -- features par défaut apparaît inactif. Supprime la ligne
                                    -- si tu ne le souhaites pas.
                                    noDefaultFeatures = true,
                                    buildScripts = { enable = true },
                                },
                                procMacro = { enable = true },
                            },
                        },
                    },
                }
            end
        end,
    },

    -- Versions, features et mises à jour des dépendances dans Cargo.toml
    {
        'saecki/crates.nvim',
        tag = 'stable',
        event = { 'BufRead Cargo.toml' },
        opts = {
            -- Passe par le LSP : K, <leader>ca et la complétion fonctionnent tels quels
            lsp = {
                enabled = true,
                actions = true,
                completion = true,
                hover = true,
            },
        },
    },
}
