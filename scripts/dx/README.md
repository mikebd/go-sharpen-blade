# Local developer experience tooling

This directory contains local developer-experience tooling: scripts developers
are likely to run on their own machines to support local development workflows.

It is intentionally not a general-purpose scripts directory. CI scripts belong
under `scripts/ci/`. Scripts intended for hosted environments, deployment
automation, or application/runtime execution do not belong under `scripts/dx/`.

## Worktree support

The tooling manages local-development links that are useful in Git worktrees.
`setup-worktree-links.sh` creates missing links for a target
worktree, supports `--dry-run`, and never overwrites existing files,
directories, or symlinks.

The helper currently links the primary worktree’s `.context` directory when
the target worktree does not already have one. Its shared implementation is
resolved from the local `bash-scripts` checkout, defaulting to
`$HOME/src/mikebd/bash/scripts`; set and export
`MIKEBD_BASH_SCRIPTS_ROOT` to use another checkout.

This is a local developer-workflow dependency only. It is not used by CI,
deployment automation, or the application runtime.
