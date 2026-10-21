-- Nvim-tree is a Neovim plugin to browse the file system
-- https://github.com/nvim-tree/nvim-tree.lua

-- Icons come from mini.icons (see lua/core/ui.lua), so the
-- real nvim-web-devicons plugin is not needed.
vim.pack.add {
  'https://github.com/nvim-tree/nvim-tree.lua',
}

vim.keymap.set('n', '\\', '<Cmd>NvimTreeFindFile<CR>', { desc = 'NvimTree reveal', silent = true })
vim.keymap.set('n', '<leader>e', '<Cmd>NvimTreeToggle<CR>', { desc = 'Toggle file explorer' })

local M = {}

local function is_tree_win(win)
  local buf = vim.api.nvim_win_get_buf(win)
  return vim.bo[buf].filetype == 'NvimTree'
end

-- Directory of the node under the tree's cursor, so fzf-lua searches can be
-- scoped to it. Returns nil when the tree isn't focused or the node is the root.
function M.tree_search_dir()
  if not is_tree_win(vim.api.nvim_get_current_win()) then return nil end
  local ok, node = pcall(require('nvim-tree.api').tree.get_node_under_cursor)
  if not ok or not node or not node.absolute_path then return nil end
  if node.type == 'directory' then return node.absolute_path end
  if node.parent and node.parent.absolute_path then return node.parent.absolute_path end
  return nil
end

-- Keep the single full-width statusline showing the main buffer while the
-- nvim-tree window is focused. See lua/custom/statusline.lua.
vim.api.nvim_create_autocmd('BufWinEnter', {
  pattern = 'NvimTree_*',
  callback = function(ev)
    local win = vim.fn.bufwinid(ev.buf)
    if win ~= -1 then vim.api.nvim_win_set_option(win, 'statusline', '%!v:lua.require("custom.statusline").main_statusline()') end
  end,
})

require('nvim-tree').setup {
  renderer = {
    group_empty = true, -- group directories with a single child
  },
}

return M
