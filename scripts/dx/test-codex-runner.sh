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
CODEX_BIN="$sharpen_blade_dx_test_fake" CODEX_HOME="$sharpen_blade_dx_test_tmp_root/codex" CODEX_LAUNCHER_CONFIG="$sharpen_blade_dx_test_config" USE_RTK=1 \
  "$sharpen_blade_dx_test_target/scripts/dx/codex" --worktree-dir "$sharpen_blade_dx_test_target" -- hello
sharpen_blade_dx_test_assert_file_contains "$sharpen_blade_dx_test_fake_output" "USE_RTK=1"
sharpen_blade_dx_test_assert_file_contains "$sharpen_blade_dx_test_fake_output" "ARGS: <--sandbox> <workspace-write> <--model> <test-model>"
sharpen_blade_dx_test_assert_file_contains "$sharpen_blade_dx_test_fake_output" "model_reasoning_effort=low"
sharpen_blade_dx_test_assert_file_contains "$sharpen_blade_dx_test_fake_output" "$sharpen_blade_dx_test_add_dir"
sharpen_blade_dx_test_assert_file_contains "$sharpen_blade_dx_test_fake_output" "<hello>"
sharpen_blade_dx_test_assert_file_contains "$sharpen_blade_dx_test_fake_output" "PWD=$sharpen_blade_dx_test_target"

echo "PASS: Codex runner tests"
