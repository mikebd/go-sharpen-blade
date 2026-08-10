#!/usr/bin/env bash

# Compatibility shim for local callers that source this command-check helper.

# shellcheck source=shared-bash.sh disable=SC1091
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)/shared-bash.sh"
sharpen_blade_dx_source_shared codex/launcher/requirements.sh

require_command() {
  mikebd_launcher_require_command "$@"
}

require_git() {
  mikebd_launcher_require_git
}

require_jq() {
  mikebd_launcher_require_jq
}

require_codex() {
  mikebd_launcher_require_codex
}
