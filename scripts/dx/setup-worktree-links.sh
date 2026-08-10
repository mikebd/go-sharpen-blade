#!/usr/bin/env bash

set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
# shellcheck source=shared-bash.sh disable=SC1091
source "$script_dir/shared-bash.sh"
sharpen_blade_dx_source_shared codex/launcher/requirements.sh
sharpen_blade_dx_source_shared git/worktree-links.sh
mikebd_launcher_require_git

sharpen_blade_worktree_links_usage() {
  cat <<'EOF'
Usage: scripts/dx/setup-worktree-links.sh [--target <worktree-path>] [--dry-run]

Creates missing local-development symlinks in a secondary worktree.

Current rules:
- Link .context/ from the primary worktree when missing.
- Never overwrite existing files, directories, or symlinks.
EOF
}

sharpen_blade_worktree_link_rules() {
  mikebd_worktree_links_add_relative .context
}

for argument in "$@"; do
  case "$argument" in
    -h|--help)
      sharpen_blade_worktree_links_usage
      exit 0
      ;;
  esac
done

mikebd_worktree_links_main sharpen_blade_worktree_link_rules "$@"
