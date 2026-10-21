# nvim

Personal Neovim configuration, based on [kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim)
and restructured into modules. Uses the built-in `vim.pack` plugin manager
(Neovim 0.12+), so there is no plugin-manager bootstrap: plugins are installed on
first start.

```
init.lua                  entry point (options -> keymaps -> plugins)
lua/core/                 base config
  options.lua             vim options, leader, nerd-font flag
  keymaps.lua             non-plugin keymaps, diagnostics config, autocmds
  pack.lua                `vim.pack` build hooks (LuaSnip, nvim-treesitter)
  ui.lua                  gitsigns, which-key, todo-comments, mini.* modules
  lsp.lua                 fidget, LspAttach keymaps, servers, mason
  format.lua              conform.nvim (<leader>f)
  completion.lua          blink.cmp + LuaSnip
  treesitter.lua          parser install/attach, folds, indentation
  util.lua                `gh()` helper for GitHub URLs
lua/custom/               personal config
  colorscheme.lua         gruvbox (hard contrast)
  statusline.lua          keeps the global statusline on the main buffer
  plugins/*.lua           one file per plugin; all files are auto-loaded
  jdtls.lua               jdtls workspace paths + `:JdtCleanWorkspaces`
ftplugin/java.lua         nvim-jdtls launcher (jdtls from Homebrew)
```

## Requirements

- Neovim 0.12+ (`vim.pack`)
- `git`, `make`, `unzip`, a C compiler
- `fzf`, `ripgrep`, `fd` (fzf-lua), `tree-sitter` CLI (parser builds)
- A Nerd Font (set `vim.g.have_nerd_font = false` in `lua/core/options.lua` otherwise)
- Java support: `jdtls` (`brew install jdtls`) and a JDK 25+ for the language
  server (the formula pulls in `openjdk`); project JDKs are registered as
  `java.configuration.runtimes` in `ftplugin/java.lua`. Set
  `vim.g.jdtls_java_executable` to pick the server JDK explicitly

Mason installs the language servers/tools; press `:Mason` to inspect.

## Operations

| What                      | How                                              |
| ------------------------- | ------------------------------------------------ |
| Install / update plugins  | `:lua vim.pack.update()`                         |
| Pending-update check      | `:lua vim.pack.update(nil, { offline = true })`  |
| Inspect plugin state      | `:lua vim.print(vim.pack.get())`                 |
| Install LSPs / tools      | `:Mason` / `:MasonInstall <pkg>`                  |
| Format the config itself  | `stylua lua ftplugin`                            |
| Clean up jdtls workspaces | `:JdtCleanWorkspaces` (`!` skips the prompt)     |

`nvim-pack-lock.json` is tracked: plugin revisions are reproducible, and
`:lua vim.pack.update(nil, { target = 'lockfile' })` reverts to the locked state.

## Adding a plugin

Drop a file into `lua/custom/plugins/`:

```lua
vim.pack.add { 'https://github.com/owner/repo' }
require('repo').setup {}
```

Everything in that directory is loaded (alphabetically, after `lua/core/`), so no
registration step is needed.
