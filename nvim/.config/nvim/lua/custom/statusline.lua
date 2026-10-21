-- Single full-width statusline helpers (used with laststatus = 3)
--
-- With a global statusline, the statusline is evaluated in the context of the
-- focused window. When the focused window is NvimTree, we re-render the main
-- buffer's statusline so the single full-width statusline keeps showing the
-- main buffer even while the tree window is focused.

local M = {}

local function is_tree_win(win)
  local buf = vim.api.nvim_win_get_buf(win)
  return vim.bo[buf].filetype == 'NvimTree'
end

-- Render the main buffer's statusline, so the single full-width statusline
-- keeps showing the main buffer even while the nvim-tree window is focused.
function M.main_statusline()
  local actual = vim.g.actual_curwin
  local win
  if type(actual) == 'number' and actual ~= 0 and vim.api.nvim_win_is_valid(actual) and not is_tree_win(actual) then
    win = actual
  else
    local alt = vim.fn.win_getid(vim.fn.winnr '#')
    if alt ~= 0 and vim.api.nvim_win_is_valid(alt) and not is_tree_win(alt) then
      win = alt
    else
      local tab = vim.api.nvim_win_get_tabpage(0)
      for _, w in ipairs(vim.api.nvim_list_wins()) do
        if vim.api.nvim_win_get_tabpage(w) == tab and not is_tree_win(w) then
          win = w
          break
        end
      end
    end
  end
  if not win then return '' end
  return vim.api.nvim_win_call(win, function() return vim.api.nvim_eval_statusline(require('mini.statusline').active(), {}).str end)
end

return M
