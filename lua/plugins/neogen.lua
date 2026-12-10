-- lua/plugins/neogen.lua
-- Documentation generator using Neogen

local function generate(kind)
    return function()
        require('neogen').generate { type = kind }
    end
end

return {
    {
        'danymat/neogen',
        dependencies = {
            'nvim-treesitter/nvim-treesitter',
            'L3MON4D3/LuaSnip',
        },
        keys = {
            { '<leader>nf', generate 'func', desc = '[N]eogen [F]unction documentation' },
            { '<leader>nc', generate 'class', desc = '[N]eogen [C]lass documentation' },
            { '<leader>nt', generate 'type', desc = '[N]eogen [T]ype documentation' },
            { '<leader>nF', generate 'file', desc = '[N]eogen [F]ile documentation' },
            { '<leader>ng', generate(nil), desc = '[N]eogen [G]enerate documentation' },
        },
        opts = {
            enabled = true,
            snippet_engine = 'luasnip',
            -- Active les langages que tu utilises
            languages = {
                c = { template = { annotation_convention = 'doxygen' } },
                cpp = { template = { annotation_convention = 'doxygen' } },
                rust = { template = { annotation_convention = 'rustdoc' } },
                python = { template = { annotation_convention = 'google_docstrings' } },
                lua = { template = { annotation_convention = 'ldoc' } },
            },
        },
    },
}
