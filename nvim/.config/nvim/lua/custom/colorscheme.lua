-- Colorscheme configuration
-- Kanagawa (wave)
-- https://github.com/rebelot/kanagawa.nvim

local gh = require('core.util').gh

vim.pack.add { gh 'rebelot/kanagawa.nvim' }
require('kanagawa').setup {
  theme = 'wave', -- wave (default), dragon, or lotus
}

-- Load the colorscheme
vim.o.background = 'dark'
vim.cmd.colorscheme 'kanagawa'
