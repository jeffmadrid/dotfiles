# dotfiles

Personal dotfiles managed with [GNU stow](https://www.gnu.org/software/stow/).

## herd

`script/script/herd` (stowed to `~/script/herd`, with `~/script` on `PATH`)
is a query router for [herdr](https://herdr.dev):

    herd [-a <kind>] <branch> [query...]

The branch is the address: its worktree-backed workspace is created, opened,
or reused, and each query starts a fresh agent session with the query in a
new pane stacked on the workspace's first tab (nvim left, agents right). With
no query it just focuses the workspace.

The agent kind (`opencode`, `claude`, `codex`, …) defaults to `$HERD_AGENT`
or `opencode`; override per call with `-a`/`--agent`. Kinds are validated
against the installed herdr.

Guard: if the worktree already exists and has pending (uncommitted) changes,
a query dispatch stops and reports them — commit, stash, or clean first.
Focus-only calls (no query) are never blocked.

Must run inside a herdr pane (`HERDR_ENV=1`); requires `jq`.

