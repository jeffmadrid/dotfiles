-- markview.nvim - in-buffer preview for markdown, LaTeX, Typst, etc.
-- https://github.com/OXY2DEV/markview.nvim

vim.pack.add { 'https://github.com/OXY2DEV/markview.nvim' }

require('markview').setup {
  preview = {
    -- mini.icons is set up in init.lua when a Nerd Font is available
    icon_provider = 'mini',
    -- Hybrid mode: show the node under the cursor as raw text while the rest
    -- of the buffer stays rendered, so editing stays practical
    hybrid_modes = { 'n' },
  },
}

vim.keymap.set('n', '<leader>tm', '<Cmd>Markview Toggle<CR>', { desc = '[T]oggle [M]arkview preview' })
vim.keymap.set('n', '<leader>tM', '<Cmd>Markview SplitToggle<CR>', { desc = '[T]oggle [M]arkview split preview' })
