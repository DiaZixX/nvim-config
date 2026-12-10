-- lua/plugins/comment.lua
-- Configuration avancée pour les commentaires avec keymaps personnalisés

return {
    {
        'numToStr/Comment.nvim',
        event = { 'BufReadPre', 'BufNewFile' },
        config = function()
            -- Pas de pre_hook ts_context_commentstring : il impose /* */ en C.
            -- Comment.nvim choisit seul : // pour les lignes, /* */ pour les blocs.
            -- Configuration de Comment.nvim
            require('Comment').setup {
                -- Ajout d'espace après le symbole de commentaire
                padding = true,

                -- Garde le curseur à sa position lors du toggle
                sticky = true,

                -- Lignes à ignorer (pattern pour les lignes vides)
                ignore = '^$',

                -- Configuration des mappings
                toggler = {
                    line = '<leader>cc', -- Toggle comment pour la ligne courante
                    block = '<leader>cb', -- Toggle block comment
                },
                opleader = {
                    line = 'gc', -- Opérateur (ex: gc3j, gcap)
                    block = 'gb', -- Opérateur bloc (ex: gbap)
                },

                -- Mappings additionnels
                extra = {
                    above = '<leader>cO', -- Ajouter commentaire ligne au-dessus
                    below = '<leader>co', -- Ajouter commentaire ligne en-dessous
                    eol = '<leader>cA', -- Ajouter commentaire en fin de ligne
                },

                -- Active les mappings en mode visuel
                mappings = {
                    basic = true,
                    extra = true,
                },
            }

            -- Les mêmes raccourcis <leader> en mode visuel
            vim.keymap.set('x', '<leader>cc', '<Plug>(comment_toggle_linewise_visual)', { desc = 'Comment toggle linewise' })
            vim.keymap.set('x', '<leader>cb', '<Plug>(comment_toggle_blockwise_visual)', { desc = 'Comment toggle blockwise' })

            -- `gcc` (natif) donnerait /* */ en C : on l'aligne sur <leader>cc
            vim.keymap.set('n', 'gcc', '<leader>cc', { remap = true, desc = 'Comment toggle current line' })
        end,
    },
}
