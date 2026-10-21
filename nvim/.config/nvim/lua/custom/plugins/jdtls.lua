vim.pack.add { 'https://github.com/mfussenegger/nvim-jdtls' }

-- Remove jdtls index directories that no running server is using (see
-- lua/custom/jdtls.lua). Without `!` it lists them and asks for confirmation,
-- e.g. `:JdtCleanWorkspaces!` to delete them right away.
vim.api.nvim_create_user_command(
  'JdtCleanWorkspaces',
  function(args) require('custom.jdtls').clean(args.bang) end,
  { bang = true, desc = 'Delete jdtls workspaces not in use' }
)
