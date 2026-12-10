-- Set <space> as the leader key
-- See `:help mapleader`
--  NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Set to true if you have a Nerd Font installed and selected in the terminal
vim.g.have_nerd_font = true

-- [[ Setting options ]]
-- NOTE: You can change these options as you wish!
--  For more options, you can see `:help option-list`
require 'core.options'

-- [[ Basic Keymaps ]]
--  See `:help vim.keymap.set()`
require 'core.keymaps'

-- [[ Basic Autocommands ]]
--  See `:help lua-guide-autocommands`
require 'core.autocmds'
require 'core.substitute'

-- [[ Install `lazy.nvim` plugin manager ]]
--    See `:help lazy.nvim.txt` or https://github.com/folke/lazy.nvim for more info
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
    local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
    if vim.v.shell_error ~= 0 then
        error('Error cloning lazy.nvim:\n' .. out)
    end
end ---@diagnostic disable-next-line: undefined-field
vim.opt.rtp:prepend(lazypath)

-- [[ Configure and install plugins ]]
--  :Lazy         état des plugins (`?` pour l'aide, `q` pour fermer)
--  :Lazy update  mise à jour (pense à commiter lazy-lock.json ensuite)
require('lazy').setup(require 'plugins', {
    ui = { icons = require 'configs.lazy_ui' },
    rocks = { enabled = false },
    checker = { enabled = true, notify = false },
})

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=4 sts=4 sw=4 et
