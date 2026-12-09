-- lua/plugins/misc.lua
-- Miscellaneous utility plugins

return {
    {
        'tpope/vim-sleuth', -- Detect tabstop and shiftwidth automatically
        enabled = false, -- Disable by default
    },

    {
        'folke/todo-comments.nvim', -- Highlight TODO, NOTE, etc. in comments
        event = 'VimEnter',
        dependencies = { 'nvim-lua/plenary.nvim' },
        opts = {
            signs = false, -- Disable gutter signs
        },
    },

    {
        'echasnovski/mini.nvim', -- Collection of small independent modules
        config = function()
            -- ===== mini.ai =====
            -- Extend and create a/i textobjects
            --
            -- Builtins conservés :
            --   a( i(  a) i)  → parenthèses
            --   a[ i[  a] i]  → crochets
            --   a{ i{  a} i}  → accolades
            --   a< i<  a> i>  → chevrons
            --   a" i"  a' i'  a` i`  → quotes
            --
            -- Custom ajoutés :
            --   af / if  → fonction complète  (treesitter)
            --   ac / ic  → classe             (treesitter)
            --   ao / io  → if / for / while   (treesitter)
            --   at / it  → tag HTML/XML
            --   ad / id  → nombre entier
            --   au / iu  → function call (curseur sur le nom)
            --   ag / ig  → buffer entier
            local ai = require 'mini.ai'

            require('mini.ai').setup {
                n_lines = 500,

                custom_textobjects = {
                    -- Fonction (treesitter) — remplace le builtin basique
                    f = ai.gen_spec.treesitter { a = '@function.outer', i = '@function.inner' },

                    -- Classe (treesitter)
                    c = ai.gen_spec.treesitter { a = '@class.outer', i = '@class.inner' },

                    -- Bloc / condition / loop (treesitter)
                    -- vio → sélectionne le corps d'un if/for/while
                    o = ai.gen_spec.treesitter {
                        a = { '@block.outer', '@conditional.outer', '@loop.outer' },
                        i = { '@block.inner', '@conditional.inner', '@loop.inner' },
                    },

                    -- Tag HTML/XML  →  dit / vat
                    t = { '<([%p%w]-)%f[^<%w][^<>]->.-</%1>', '^<.->().*()</[^/]->$' },

                    -- Nombre entier  →  vid / dad
                    d = { '%f[%d]%d+' },

                    -- Function call (curseur sur le nom)  →  viu = args seulement
                    u = ai.gen_spec.function_call(),

                    -- Buffer entier  →  vig / yag
                    g = function()
                        local from = { line = 1, col = 1 }
                        local to = {
                            line = vim.fn.line '$',
                            col = math.max(vim.fn.getline('$'):len(), 1),
                        }
                        return { from = from, to = to }
                    end,
                },
            }

            -- ===== mini.surround =====
            -- Surround actions (dot-repeatable)
            --
            -- Opérateurs (suivis d'un motion ou text object) :
            --   sa<motion><char>  : Add surrounding
            --   sd<char>          : Delete surrounding
            --   sr<old><new>      : Replace surrounding
            --   sf / sF           : Find surrounding (droite / gauche)
            --   sh                : Highlight surrounding
            --
            -- Suffixes next/last :
            --   sdn / sdl         : Delete next / last surrounding
            --   srn / srl         : Replace next / last surrounding
            --
            -- Caractères utiles :
            --   )  → ()  sans espaces     (  → ( )  avec espaces
            --   }  → {}  sans espaces     {  → { }  avec espaces
            --   ]  → []  sans espaces     [  → [ ]  avec espaces
            --   "  → ""    '  → ''    `  → ``
            --   q  → ""  (alias double quote)
            --   t  → tag HTML     f  → function call
            --
            -- Exemples fréquents :
            --   saiw)   → entoure le mot de ()
            --   saiw"   → entoure le mot de ""
            --   sd"     → supprime les ""
            --   sr"'    → remplace " par '
            --   sr({    → remplace () par {}
            require('mini.surround').setup {
                search_method = 'cover_or_nearest',
                n_lines = 50,
                mappings = {
                    add = 'sa',
                    delete = 'sd',
                    find = 'sf',
                    find_left = 'sF',
                    highlight = 'sh',
                    replace = 'sr',
                    suffix_last = 'l',
                    suffix_next = 'n',
                },
            }

            -- ===== mini.indentscope =====
            -- Met en surbrillance le scope d'indentation courant (bloc / fonction)
            --
            -- Bonus : ii / ai (text objects), [i / ]i (début / fin du scope)
            local indentscope = require 'mini.indentscope'
            indentscope.setup {
                symbol = '│',
                options = { try_as_border = true },
                draw = {
                    delay = 0,
                    animation = indentscope.gen_animation.none(),
                },
            }

            -- Couleur du scope : décommente UNE seule ligne.
            -- NB : monokai-pro applique ses propres couleurs mini.* à VimEnter (en orange),
            -- donc on réapplique la nôtre après VimEnter et après chaque :colorscheme.
            local function set_indentscope_hl()
                local set = vim.api.nvim_set_hl

                -- set(0, 'MiniIndentscopeSymbol', { fg = '#ffd866', bold = true }) -- jaune
                -- set(0, 'MiniIndentscopeSymbol', { fg = '#ff6188', bold = true }) -- rouge
                -- set(0, 'MiniIndentscopeSymbol', { fg = '#a9dc76', bold = true }) -- vert

                -- Ou lié à un groupe du thème :
                -- set(0, 'MiniIndentscopeSymbol', { link = 'String' })
                set(0, 'MiniIndentscopeSymbol', { link = 'Comment' })
                --set(0, 'MiniIndentscopeSymbol', { link = 'LineNr' })
                -- set(0, 'MiniIndentscopeSymbol', { link = 'DiagnosticWarn' })
                -- set(0, 'MiniIndentscopeSymbol', { link = 'DiagnosticError' })
                -- set(0, 'MiniIndentscopeSymbol', { link = 'DiagnosticOk' })
            end
            set_indentscope_hl()
            local indentscope_group = vim.api.nvim_create_augroup('MiniIndentscopeHl', { clear = true })
            vim.api.nvim_create_autocmd({ 'VimEnter', 'ColorScheme' }, {
                group = indentscope_group,
                callback = function()
                    vim.schedule(set_indentscope_hl) -- après les handlers de monokai-pro
                end,
            })

            -- Désactiver dans les buffers spéciaux
            vim.api.nvim_create_autocmd('FileType', {
                pattern = { 'help', 'neo-tree', 'lazy', 'mason', 'dashboard', 'TelescopePrompt', 'checkhealth' },
                callback = function()
                    vim.b.miniindentscope_disable = true
                end,
            })
        end,
    },
}
