-- lua/util/lualine.lua
-- Composants lualine inspirés de LazyVim, sans dépendre de LazyVim ni de snacks.nvim

local M = {}

-- Mélange deux couleurs '#rrggbb' : ratio = part de la première
local function blend(color, background, ratio)
    local result = '#'
    for i = 2, 6, 2 do
        local a = tonumber(color:sub(i, i + 1), 16)
        local b = tonumber(background:sub(i, i + 1), 16)
        result = result .. string.format('%02x', math.floor(a * ratio + b * (1 - ratio) + 0.5))
    end
    return result
end

-- Thème monokai-pro dont toute la barre change de couleur avec le mode
function M.theme()
    if not (vim.g.colors_name or ''):match '^monokai%-pro' then
        return 'auto' -- autre colorscheme : thème par défaut
    end

    local theme = vim.deepcopy(require 'lualine.themes.monokai-pro')
    local colors = require('monokai-pro').get_scheme().base
    local base = theme.normal.c

    -- COMMAND et TERMINAL ont leur propre couleur ("blue" est l'orange de monokai-pro)
    local accents = { command = colors.red, terminal = colors.cyan }
    for mode, color in pairs(accents) do
        theme[mode] = { a = { bg = color, fg = colors.black }, b = { bg = colors.dimmed5, fg = color } }
    end

    -- Teinte du centre de la barre ; le mode NORMAL reste neutre
    for _, mode in ipairs { 'insert', 'visual', 'replace', 'command', 'terminal' } do
        local section = { bg = blend(theme[mode].a.bg, base.bg, 0.2), fg = base.fg }
        theme[mode].a.gui = 'bold'
        theme[mode].c = section
        theme[mode].x = section
    end

    return theme
end

-- Couleur (foreground) d'un groupe de highlight, pour suivre le colorscheme
function M.fg(group)
    return function()
        local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
        return hl.fg and { fg = string.format('#%06x', hl.fg) } or nil
    end
end

-- Racine du projet : serveur LSP, sinon marqueur (.git, ...), sinon cwd
local function project_root()
    local buf = vim.api.nvim_get_current_buf()
    local path = vim.api.nvim_buf_get_name(buf)
    if path ~= '' then
        for _, client in ipairs(vim.lsp.get_clients { bufnr = buf }) do
            local dir = client.config.root_dir
            if dir and vim.fs.relpath(dir, path) then
                return vim.fs.normalize(dir)
            end
        end
    end
    return vim.fs.root(buf, { '.git', 'Cargo.toml', 'Makefile', 'pyproject.toml', 'go.mod' }) or vim.fn.getcwd()
end

-- Nom du projet, affiché seulement s'il diffère du dossier courant
function M.root_dir()
    local function name()
        local root = project_root()
        if root ~= vim.fs.normalize(vim.fn.getcwd()) then
            return vim.fs.basename(root)
        end
    end
    return {
        function()
            return '\u{f126d} ' .. (name() or '')
        end,
        cond = function()
            return name() ~= nil
        end,
        color = M.fg 'Special',
    }
end

-- Applique un highlight à une portion de texte à l'intérieur d'un composant
local function highlight(component, text, group, bold)
    text = text:gsub('%%', '%%%%')
    component.hl_cache = component.hl_cache or {}
    local key = group .. (bold and '_bold' or '')
    if not component.hl_cache[key] then
        local utils = require 'lualine.utils.utils'
        component.hl_cache[key] = component:create_hl({
            fg = utils.extract_highlight_colors(group, 'fg'),
            gui = bold and 'bold' or nil,
        }, 'Path_' .. key)
    end
    return component:format_hl(component.hl_cache[key]) .. text .. component:get_default_hl()
end

-- Chemin relatif raccourci (a/…/b/fichier), nom en gras, coloré si modifié
function M.pretty_path()
    return function(self)
        local path = vim.fn.expand '%:p'
        if path == '' then
            return ''
        end
        path = vim.fs.normalize(path)
        path = vim.fs.relpath(vim.fn.getcwd(), path) or vim.fs.relpath(project_root(), path) or path

        local parts = vim.split(path, '/', { trimempty = true })
        if #parts > 3 then
            parts = { parts[1], '…', parts[#parts - 1], parts[#parts] }
        end

        local name = table.remove(parts)
        local result = highlight(self, name, vim.bo.modified and 'MatchParen' or 'Normal', true)
        if #parts > 0 then
            result = table.concat(parts, '/'):gsub('%%', '%%%%') .. '/' .. result
        end
        if vim.bo.readonly then
            result = result .. highlight(self, ' \u{f033e}', 'MatchParen')
        end
        return result
    end
end

-- Hôte remote-sshfs actif (sans charger le plugin s'il ne l'est pas déjà)
local function remote_connection()
    local conn = package.loaded['remote-sshfs.connections']
    if conn and conn.is_connected() then
        return conn
    end
end

M.remote = {
    function()
        local host = remote_connection().get_current_host() or {}
        return '\u{f003b} ' .. (host.Name or 'remote')
    end,
    cond = function()
        return remote_connection() ~= nil
    end,
}

return M
