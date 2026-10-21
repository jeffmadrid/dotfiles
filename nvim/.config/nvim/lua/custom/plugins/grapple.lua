-- Grapple - tag important files and jump to them by index
-- https://github.com/cbochs/grapple.nvim
--
-- Harpoon-style workflow with scopes: tags are namespaced to a project, here
-- the git repository *and* branch, so each worktree/branch keeps its own
-- shortlist. Tags also remember their cursor position and persist across
-- restarts (JSON blobs under stdpath('data')/grapple).
--
-- Quickstart:
--  - <leader>a  toggle a tag on the current file
--  - <leader>1  jump to tag 1 (… through 9; empty slots are a no-op)
--  - <leader>A  open the tags window: <CR> open, 1-9 quick select, R rename,
--               dd delete, - browse scopes
--
-- Icons come from mini.icons (see lua/core/ui.lua), so the real
-- nvim-web-devicons plugin is not needed.

vim.pack.add { 'https://github.com/cbochs/grapple.nvim' }

require('grapple').setup {
  -- Scope tags to the repo + branch, falling back to cwd outside a git repo.
  -- (Use 'git' instead to share one list across all branches of a repo.)
  scope = 'git_branch',
  icons = vim.g.have_nerd_font,
  -- Highlight the tag for the current buffer and flag tags whose file is gone
  status = true,
  -- Show paths relative to the scope root rather than the absolute path
  style = 'relative',
}

vim.keymap.set('n', '<leader>a', '<Cmd>Grapple toggle<CR>', { desc = 'Toggle grapple tag' })
vim.keymap.set('n', '<leader>A', '<Cmd>Grapple toggle_tags<CR>', { desc = 'Grapple tags window' })

for i = 1, 9 do
  vim.keymap.set('n', '<leader>' .. i, function()
    local grapple = require 'grapple'
    -- Nothing to jump to: stay put instead of surfacing a "tag not found" error
    if grapple.exists { index = i } then grapple.select { index = i } end
  end, { desc = 'Grapple tag ' .. i })
end

-- Show a pin next to the filename while the buffer is tagged. The scope is
-- cached (see Grapple's `git_branch` scope), so this is cheap on redraw.
local statusline = require 'mini.statusline'
local filename = statusline.section_filename
statusline.section_filename = function(args)
  local name = filename(args)
  -- pcall: a statusline expression that errors would break the whole line
  local ok, tagged = pcall(require('grapple').exists)
  if not ok or not tagged then return name end
  return name .. (vim.g.have_nerd_font and ' 󰛢' or ' [tagged]')
end
