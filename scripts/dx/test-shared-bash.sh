#!/usr/bin/env bash

# Variables are initialized by test-lib.sh.
# shellcheck disable=SC2154

set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
# shellcheck source=test-lib.sh disable=SC1091
source "$script_dir/test-lib.sh"
trap 'sharpen_blade_dx_test_cleanup' EXIT

# shellcheck source=shared-bash.sh disable=SC1091
source "$sharpen_blade_dx_test_repo_root/scripts/dx/shared-bash.sh"
resolved="$(MIKEBD_BASH_SCRIPTS_ROOT="$sharpen_blade_dx_test_shared_bash_root" sharpen_blade_dx_shared_bash_root)"
[ "$resolved" = "$sharpen_blade_dx_test_shared_bash_root" ] || sharpen_blade_dx_test_fail "shared checkout override resolved to $resolved"

sharpen_blade_dx_test_setup_fixture
if MIKEBD_BASH_SCRIPTS_ROOT="$sharpen_blade_dx_test_tmp_root/missing-shared-checkout" \
  "$sharpen_blade_dx_test_target/scripts/dx/setup-worktree-links.sh" --help >"$sharpen_blade_dx_test_tmp_root/missing-shared-output" 2>&1; then
  sharpen_blade_dx_test_fail "Codex runner succeeded without the shared checkout"
fi
sharpen_blade_dx_test_assert_file_contains "$sharpen_blade_dx_test_tmp_root/missing-shared-output" "MIKEBD_BASH_SCRIPTS_ROOT"

echo "PASS: shared Bash resolver tests"
