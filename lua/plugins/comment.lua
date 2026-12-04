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
                -- Hook appelé après le toggle (rien par défaut)
                post_hook = function() end,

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
                    line = '<leader>cc', -- Opérateur pour commenter (ex: <leader>c3j pour 3 lignes)
                    block = '<leader>cb', -- Opérateur pour block comment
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
        end,
    },
}
