-- Java language server (Eclipse JDT LS) via nvim-jdtls.
-- Generic LSP keymaps live in lua/core/lsp.lua's LspAttach autocmd; the
-- jdtls-specific `:Jdt*` commands are registered automatically by nvim-jdtls.
-- jdtls itself comes from Homebrew (`brew install jdtls`), not from Mason.

if vim.fn.executable 'jdtls' == 0 then
  vim.notify_once('[jdtls] jdtls not found; install it with `brew install jdtls`', vim.log.levels.ERROR)
  return
end

-- The JDK running the language server must be 25+ (Homebrew's jdtls bundles
-- are built against Java 25), and it is kept separate from the project JDK:
-- `jenv` swaps `java`/`$JAVA_HOME` per directory, which would otherwise make
-- the server follow the project's (possibly older) JDK. See
-- lua/custom/jdtls.lua; override with
-- `vim.g.jdtls_java_executable = '/path/to/jdk-25/bin/java'` if needed.
local java = require('custom.jdtls').server_java()
if not java then
  vim.notify_once('[jdtls] no Java 25+ runtime found for the language server; `brew install openjdk` or set vim.g.jdtls_java_executable', vim.log.levels.ERROR)
  return
end

local ok, jdtls = pcall(require, 'jdtls')
if not ok then
  vim.notify_once('[jdtls] nvim-jdtls is not available yet; run :lua vim.pack.update() or restart Neovim', vim.log.levels.ERROR)
  return
end

-- Find the project root directory
local root_markers = {
  '.git',
  'mvnw',
  'gradlew',
  'pom.xml',
  'build.gradle',
  'build.gradle.kts',
  'settings.gradle',
  'settings.gradle.kts',
  '.project',
  'build.xml',
}
local root_dir = require('jdtls.setup').find_root(root_markers)
if not root_dir then
  -- Loose .java files get no classpath anyway, and every attach would spawn a
  -- full server (per directory) plus write .project/.settings next to them.
  vim.notify_once('[jdtls] not attaching: no project root found (looked for .git, mvnw, gradlew, pom.xml, build.gradle, ...)', vim.log.levels.INFO)
  return
end

-- Per-project workspace (index) directory, see lua/custom/jdtls.lua.
-- `:JdtCleanWorkspaces` removes the ones no server is using.
local workspace_dir = require('custom.jdtls').workspace_dir(root_dir)

-- Projects that target an older release need a matching runtime, otherwise
-- jdtls reports "Java XY language features are not available". Only runtimes
-- whose path exists are registered; add your own if you install more JDKs.
local runtimes = {}
for _, runtime in ipairs {
  { name = 'JavaSE-17', path = '/opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home' },
  { name = 'JavaSE-21', path = vim.env.JAVA_HOME, default = true },
} do
  if runtime.path and vim.uv.fs_stat(runtime.path) then runtimes[#runtimes + 1] = runtime end
end

-- The command to start the language server
local config = {
  cmd = {
    'jdtls',
    '--java-executable',
    java,
    '-data',
    workspace_dir,
  },
  root_dir = root_dir,
  -- Give jdtls the same completion capabilities as every other LSP server.
  -- nvim-jdtls calls vim.lsp.start() directly, so blink.cmp's `vim.lsp.config('*')`
  -- wildcard is not applied automatically.
  capabilities = require('blink.cmp').get_lsp_capabilities(),
  settings = {
    java = {
      configuration = {
        -- Default is `interactive`: a dialog on every pom.xml/build.gradle
        -- change. `automatic` re-imports silently; use `disabled` plus
        -- `:JdtUpdateConfig` if you prefer to sync classpaths by hand.
        updateBuildConfiguration = 'automatic',
        runtimes = runtimes,
      },
      inlayHints = {
        parameterNames = { enabled = 'all' }, -- `literals` is the server default
        variableTypes = { enabled = true },
      },
      -- Uncomment to format with a project style instead of the built-in
      -- Eclipse profile, e.g. the Google Java Format XML:
      -- format = { settings = { url = vim.fn.stdpath 'config' .. '/java-google-style.xml' } },
      -- Run organize imports on every save (also available as a code action,
      -- `gra`, or with `:lua require('jdtls').organize_imports()`):
      -- saveActions = { organizeImports = true },
    },
  },
}

-- Attach to the current buffer
jdtls.start_or_attach(config)

-- Show inlay hints for Java buffers by default; `<leader>th` toggles them for
-- the current buffer (see lua/core/lsp.lua). jdtls handles hint requests without
-- advertising `inlayHintProvider`, so this is not gated on `supports_method()`;
-- enabling them is a no-op for servers that ignore hints.
vim.api.nvim_create_autocmd('LspAttach', {
  buffer = 0,
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client.name == 'jdtls' then vim.lsp.inlay_hint.enable(true, { bufnr = args.buf }) end
  end,
})
