vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

vim.opt["tabstop"] = 4
vim.opt["shiftwidth"] = 4

require('themes.theme')

require('core.keybinds')

require('plugins.tscope')
require('plugins.wakatime')
require('plugins.treesitter')
require('plugins.lsp')
