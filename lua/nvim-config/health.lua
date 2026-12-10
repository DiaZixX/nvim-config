-- lua/nvim-config/health.lua
-- :checkhealth nvim-config

local required = {
    git = 'gestion des plugins',
    make = 'telescope-fzf-native, LuaSnip',
    cc = 'compilation des parsers treesitter',
    ['tree-sitter'] = 'installation des parsers (nvim-treesitter main)',
    curl = 'téléchargement des parsers et des outils Mason',
    tar = 'installation des parsers',
    unzip = 'installation des outils Mason',
    rg = 'recherche Telescope (live grep)',
}

local optional = {
    lazygit = '<leader>gg',
    cargo = 'Rust',
    python3 = 'Python, debugger, remote LSP',
    java = 'jdtls',
    latexmk = 'compilation LaTeX',
    zathura = 'visualisation LaTeX',
    docker = 'devcontainers',
    sshfs = 'développement distant',
}

local function check_executables(list, report)
    local names = vim.tbl_keys(list)
    table.sort(names)
    for _, exe in ipairs(names) do
        if vim.fn.executable(exe) == 1 then
            vim.health.ok(string.format("'%s' trouvé", exe))
        else
            report(string.format("'%s' introuvable (%s)", exe, list[exe]))
        end
    end
end

return {
    check = function()
        vim.health.start 'nvim-config: Neovim'
        local version = tostring(vim.version())
        if vim.fn.has 'nvim-0.12' == 1 then
            vim.health.ok('Neovim ' .. version)
        else
            vim.health.error('Neovim ' .. version .. ' : la version 0.12 ou plus est requise')
        end

        vim.health.start 'nvim-config: outils requis'
        check_executables(required, vim.health.error)

        vim.health.start 'nvim-config: outils optionnels'
        check_executables(optional, vim.health.warn)
    end,
}
