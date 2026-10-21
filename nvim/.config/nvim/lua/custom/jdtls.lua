-- Java / nvim-jdtls workspace helpers.
--
-- eclipse.jdt.ls keeps a large index per project in the `-data` directory
-- (tens to hundreds of MB). It is disposable cache, but rebuilding it costs a
-- re-index, so workspaces live under `stdpath('state')` and are removed
-- explicitly with `:JdtCleanWorkspaces` (see lua/custom/plugins/jdtls.lua).

local M = {}

--- Roots scanned by `:JdtCleanWorkspaces`; the current location comes first.
M.roots = {
  vim.fn.stdpath 'state' .. '/jdtls-workspaces',
  -- Previous location (`stdpath('data')/site/workspace`); still scanned so
  -- leftovers from older configs can be cleaned up too.
  vim.fn.stdpath 'data' .. '/site/workspace',
}

--- @param kb number
--- @return string
local function human_size(kb)
  local units = { 'KB', 'MB', 'GB' }
  local i = 1
  while kb >= 1024 and i < #units do
    kb = kb / 1024
    i = i + 1
  end
  return ('%.1f %s'):format(kb, units[i])
end

--- @param dir string
--- @return number size in kilobytes
local function size_kb(dir)
  local out = vim.fn.system { 'du', '-sk', dir }
  return tonumber(out:match '^(%d+)') or 0
end

--- Workspace (index) directory for a project. The hash keeps projects with the
--- same directory name from sharing - and corrupting - a workspace.
--- @param root_dir string
--- @return string
function M.workspace_dir(root_dir)
  vim.fn.mkdir(M.roots[1], 'p')
  local project = vim.fn.fnamemodify(root_dir, ':p:h:t')
  return ('%s/%s-%s'):format(M.roots[1], project, vim.fn.sha256(root_dir):sub(1, 8))
end

--- JDK that runs the language server. Homebrew's jdtls bundles need Java 25+
--- and `jenv` makes `java`/`$JAVA_HOME` follow the working directory, so probe
--- candidates once per session instead of trusting the environment. Override
--- with `vim.g.jdtls_java_executable` / `$JDTLS_JAVA`.
--- @return string?
function M.server_java()
  if vim.g.jdtls_java_executable then return vim.g.jdtls_java_executable end
  if vim.g.jdtls_server_java then return vim.g.jdtls_server_java end

  local candidates = {
    vim.env.JDTLS_JAVA or '',
    -- Homebrew `openjdk`, the JDK the jdtls formula is built against.
    '/opt/homebrew/opt/openjdk/libexec/openjdk.jdk/Contents/Home/bin/java',
    vim.env.JAVA_HOME and (vim.env.JAVA_HOME .. '/bin/java') or '',
    vim.fn.exepath 'java',
  }
  for _, candidate in ipairs(candidates) do
    if candidate ~= '' and vim.uv.fs_stat(candidate) then
      local major = tonumber((vim.fn.system { candidate, '-version' }):match 'version "(%d+)') or 0
      if major >= 25 then
        vim.g.jdtls_server_java = candidate
        return candidate
      end
    end
  end
end

--- Data dirs of jdtls clients running in *this* Neovim instance.
--- @return table<string, true>
local function active_workspaces()
  local active = {}
  for _, client in ipairs(vim.lsp.get_clients { name = 'jdtls' }) do
    if not client:is_stopped() then
      local cmd = client.config.cmd or {}
      for i, part in ipairs(cmd) do
        if part == '-data' or part == '--data' then active[vim.fs.normalize(cmd[i + 1] or '')] = true end
      end
    end
  end
  return active
end

--- @return { path: string, name: string, active: boolean, kb: number }[]
local function workspace_entries()
  local active = active_workspaces()
  -- A server started by *another* Neovim instance (or left behind by one) is
  -- not visible through `vim.lsp.get_clients()`, but its process command line
  -- still contains the `-data` path.
  local processes = vim.fn.executable 'ps' == 1 and vim.fn.system { 'ps', '-axo', 'command=' } or ''

  local entries = {}
  for _, root in ipairs(M.roots) do
    for name, _ in vim.fs.dir(root) do
      local path = vim.fs.normalize(('%s/%s'):format(root, name))
      local stat = vim.uv.fs_stat(path)
      if stat and stat.type == 'directory' then
        entries[#entries + 1] = {
          path = path,
          name = name,
          active = active[path] == true or processes:find(path, 1, true) ~= nil,
          kb = size_kb(path),
        }
      end
    end
  end
  table.sort(entries, function(a, b) return a.name < b.name end)
  return entries
end

--- Delete workspaces that no running jdtls process is using.
--- @param force boolean? skip the confirmation prompt
function M.clean(force)
  local stale = vim.tbl_filter(function(entry) return not entry.active end, workspace_entries())
  if #stale == 0 then
    vim.notify('[jdtls] no unused workspaces to clean', vim.log.levels.INFO)
    return
  end

  local total_kb = 0
  local lines = {}
  for _, entry in ipairs(stale) do
    total_kb = total_kb + entry.kb
    lines[#lines + 1] = ('  %-48s %10s'):format(entry.name, human_size(entry.kb))
  end

  vim.notify('jdtls workspaces not in use:\n' .. table.concat(lines, '\n'))
  local prompt = ('Delete %d workspace(s) and free %s?'):format(#stale, human_size(total_kb))
  if not force and vim.fn.confirm(prompt, '&Delete\n&Cancel', 2) ~= 1 then return end

  local freed_kb, failed = 0, {}
  for _, entry in ipairs(stale) do
    if vim.fn.delete(entry.path, 'rf') == 0 then
      freed_kb = freed_kb + entry.kb
    else
      failed[#failed + 1] = entry.name
    end
  end

  vim.notify(('[jdtls] removed %d workspace(s), freed %s'):format(#stale - #failed, human_size(freed_kb)))
  if #failed > 0 then vim.notify('[jdtls] could not remove: ' .. table.concat(failed, ', '), vim.log.levels.WARN) end
end

return M
