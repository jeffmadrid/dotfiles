-- Neovim configuration entry point (based on kickstart.nvim)
--
-- Uses the built-in `vim.pack` plugin manager (Neovim 0.12+).
--  See `:help vim.pack`, or lua/core/pack.lua for the build hooks.
--
-- Layout:
--   lua/core/        base config: options, keymaps, and core plugin setups
--   lua/custom/      personal plugins and overrides (plugins/ is auto-loaded)

-- Set up options and keymaps before plugins (leader key must be set first)
require 'core.options'
require 'core.keymaps'

-- Register vim.pack build hooks before any plugin is installed/updated
require 'core.pack'

-- Core plugins
require 'core.ui'
require 'core.lsp'
require 'core.format'
require 'core.completion'
require 'core.treesitter'

-- Personal plugins and colorscheme
require 'custom.colorscheme'
require 'custom.plugins'

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
