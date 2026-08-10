#!/usr/bin/env bash

# Variables are initialized by test-lib.sh.
# shellcheck disable=SC2154

set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
# shellcheck source=test-lib.sh disable=SC1091
source "$script_dir/test-lib.sh"
trap 'sharpen_blade_dx_test_cleanup' EXIT

sharpen_blade_dx_test_setup_fixture
"$sharpen_blade_dx_test_target/scripts/dx/setup-worktree-links.sh" \
  --target "$sharpen_blade_dx_test_target" >"$sharpen_blade_dx_test_tmp_root/link-output"
sharpen_blade_dx_test_assert_symlink \
  "$sharpen_blade_dx_test_target/.context" \
  "$sharpen_blade_dx_test_primary/.context"
sharpen_blade_dx_test_assert_file_contains \
  "$sharpen_blade_dx_test_tmp_root/link-output" \
  "created=1"

"$sharpen_blade_dx_test_target/scripts/dx/setup-worktree-links.sh" \
  --target "$sharpen_blade_dx_test_target" >"$sharpen_blade_dx_test_tmp_root/link-output-second"
sharpen_blade_dx_test_assert_file_contains \
  "$sharpen_blade_dx_test_tmp_root/link-output-second" \
  "skipped_existing=1"

echo "PASS: worktree-link tests"
