-- Colorscheme configuration
-- Gruvbox with hard contrast
-- https://github.com/ellisonleao/gruvbox.nvim

local gh = require('core.util').gh

vim.pack.add { gh 'ellisonleao/gruvbox.nvim' }
require('gruvbox').setup {
  contrast = 'hard', -- hard contrast variant
}

-- Load the colorscheme
vim.o.background = 'dark'
vim.cmd.colorscheme 'gruvbox'
