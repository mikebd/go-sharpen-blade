#!/usr/bin/env bash

# Sourceable resolver for the checkout that owns reusable DX primitives.

sharpen_blade_dx_shared_bash_root() {
  local shared_root

  shared_root="${MIKEBD_BASH_SCRIPTS_ROOT:-$HOME/src/mikebd/bash/scripts}"
  if [ ! -f "$shared_root/codex/launcher/launcher-lib.sh" ] || \
    [ ! -f "$shared_root/git/worktree-links.sh" ]; then
    echo "error: shared mikebd/bash-scripts checkout is unavailable: $shared_root" >&2
    echo "hint: set MIKEBD_BASH_SCRIPTS_ROOT to a checkout containing the shared DX scripts" >&2
    return 1
  fi
  (cd "$shared_root" && pwd -P)
}

sharpen_blade_dx_source_shared() {
  local relative_path="$1"
  local shared_root

  shared_root="$(sharpen_blade_dx_shared_bash_root)" || return 1
  # shellcheck source=/dev/null
  source "$shared_root/$relative_path"
}
