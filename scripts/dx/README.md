# Local developer experience tooling

This directory contains local developer-experience tooling for workflows that
developers run on their own machines. It is not used by CI, production, or the
application runtime.

## Codex launchers

The repository-local adapters delegate generic launcher behavior to the shared
`bash-scripts` checkout. The default is `$HOME/src/mikebd/bash/scripts`; set
and export `MIKEBD_BASH_SCRIPTS_ROOT` before invoking a command to use another
checkout. The shared launcher keeps Codex state in its normal `~/.codex` home
unless `CODEX_HOME` is configured.

Before Codex runs, the adapter invokes `setup-worktree-links.sh`. Its only
current rule is to link the primary worktree's `.context` when the target
worktree does not already have one. Existing files, directories, and symlinks
are never overwritten. Future link rules must be added explicitly when their
local-development ownership is known.

Machine-local configuration is an optional Bash-compatible fragment at
`~/.config/codex/launcher.env`. Copy
[`launcher.env.example`](launcher.env.example) as a starting point. Set
`CODEX_LAUNCHER_CONFIG` to use another configuration file.

Create a worktree and an initially unpinned launcher with:

```sh
scripts/dx/new-worktree-launcher.sh \
  --worktree-dir "$HOME/src/mikebd/go/sharpen-blade-example" \
  --branch feature/example
```

Run the generated launcher once. After Codex displays its session ID, pin it:

```sh
scripts/dx/launcher-session.sh pin \
  --launcher "$HOME/.local/bin/codex-sharpen-blade-example" \
  --session-id SESSION_ID
```

Fork a pinned launcher into another generated launcher with:

```sh
scripts/dx/launcher-session.sh fork \
  --launcher "$HOME/.local/bin/codex-sharpen-blade-example" \
  --target-launcher "$HOME/.local/bin/codex-sharpen-blade-example-2"
```

The launcher workflow creates Git worktrees and prepares the current `.context`
link policy. It does not infer or link environment files, service files, or
other local-development files.

The fork workflow requires `jq` to parse Codex session metadata reliably. The
launcher adapters support Bash 3.2 on macOS and common GNU/Linux environments.

Run the focused adapter tests with:

```sh
scripts/dx/test.sh
```
