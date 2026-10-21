-- You can add your own plugins here or in other files in this directory!
--  I promise not to create any merge conflicts in this directory :)
--
-- See this config's README for more information

-- Iterate over all Lua files in the plugins directory and load them
-- (sorted by name, so the load order is deterministic)
local plugins_dir = vim.fs.joinpath(vim.fn.stdpath 'config', 'lua', 'custom', 'plugins')
local files = {}
for file_name, type in vim.fs.dir(plugins_dir, { follow = true }) do
  if (type == 'file' or type == 'link') and file_name:match '%.lua$' and file_name ~= 'init.lua' then files[#files + 1] = file_name end
end
table.sort(files)
for _, file_name in ipairs(files) do
  require('custom.plugins.' .. file_name:gsub('%.lua$', ''))
end
