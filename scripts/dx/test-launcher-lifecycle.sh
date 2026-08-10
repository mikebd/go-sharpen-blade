#!/usr/bin/env bash

# Variables are initialized by test-lib.sh.
# shellcheck disable=SC2154

set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
# shellcheck source=test-lib.sh disable=SC1091
source "$script_dir/test-lib.sh"
trap 'sharpen_blade_dx_test_cleanup' EXIT

sharpen_blade_dx_test_setup_fixture
sharpen_blade_dx_test_setup_fake_codex
new_target="$sharpen_blade_dx_test_tmp_root/generated worktree"
launcher="$sharpen_blade_dx_test_tmp_root/codex-generated"
(cd "$sharpen_blade_dx_test_primary" && "$sharpen_blade_dx_test_primary/scripts/dx/new-worktree-launcher.sh" \
  --worktree-dir "$new_target" \
  --branch feature/generated \
  --from HEAD \
  --launcher "$launcher") >"$sharpen_blade_dx_test_tmp_root/new-output"
sharpen_blade_dx_test_assert_file_contains "$launcher" "default_session_id=''"
sharpen_blade_dx_test_assert_file_contains "$sharpen_blade_dx_test_tmp_root/new-output" "launcher-session.sh pin"
[ ! -L "$new_target/.context" ] || sharpen_blade_dx_test_fail "launcher creation created a .context link"

CODEX_BIN="$sharpen_blade_dx_test_fake" CODEX_HOME="$sharpen_blade_dx_test_tmp_root/generated-codex-home" CODEX_LAUNCHER_CONFIG="$sharpen_blade_dx_test_config" \
  "$launcher" -- generated
sharpen_blade_dx_test_assert_file_contains "$sharpen_blade_dx_test_fake_output" "<generated>"

"$sharpen_blade_dx_test_primary/scripts/dx/launcher-session.sh" pin --launcher "$launcher" --session-id session-123
sharpen_blade_dx_test_assert_file_contains "$launcher" "default_session_id=session-123"

fork_launcher="$sharpen_blade_dx_test_tmp_root/codex-fork"
CODEX_BIN="$sharpen_blade_dx_test_fake" CODEX_HOME="$sharpen_blade_dx_test_tmp_root/generated-codex-home" CODEX_LAUNCHER_CONFIG="$sharpen_blade_dx_test_config" \
  "$sharpen_blade_dx_test_primary/scripts/dx/launcher-session.sh" fork --launcher "$launcher" --target-launcher "$fork_launcher"
sharpen_blade_dx_test_assert_file_contains "$fork_launcher" "default_session_id=child-123"
[ ! -L "$new_target/.context" ] || sharpen_blade_dx_test_fail "session lifecycle created a .context link"

echo "PASS: launcher lifecycle tests"
