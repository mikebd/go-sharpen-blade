#!/usr/bin/env bash

set -euo pipefail

test_script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
test_shared_root="${MIKEBD_BASH_SCRIPTS_ROOT:-$HOME/src/mikebd/bash/scripts}"

assert_equal() {
  local name="$1"
  local actual="$2"
  local expected="$3"
  [ "$actual" = "$expected" ] || {
    echo "FAIL: $name changed from $expected to $actual" >&2
    exit 1
  }
}

(
  set +e
  set +u
  set +o pipefail
  script_dir="caller-script-dir"
  repo_root="caller-repo-root"
  tmp_root="caller-tmp-root"
  trap ':' EXIT
  expected_exit_trap="$(trap -p EXIT)"
  # shellcheck source=test-lib.sh disable=SC1091
  source "$test_script_dir/test-lib.sh" || exit 1
  shopt -qo errexit && { echo 'FAIL: errexit was enabled' >&2; exit 1; }
  shopt -qo nounset && { echo 'FAIL: nounset was enabled' >&2; exit 1; }
  shopt -qo pipefail && { echo 'FAIL: pipefail was enabled' >&2; exit 1; }
  assert_equal script_dir "$script_dir" caller-script-dir
  assert_equal repo_root "$repo_root" caller-repo-root
  assert_equal tmp_root "$tmp_root" caller-tmp-root
  assert_equal exit_trap "$(trap -p EXIT)" "$expected_exit_trap"
  sharpen_blade_dx_test_cleanup
)

(
  export MIKEBD_BASH_SCRIPTS_ROOT="$test_shared_root"
  script_dir="caller-script-dir"
  # shellcheck source=launcher-lib.sh disable=SC1091
  source "$test_script_dir/launcher-lib.sh"
  assert_equal launcher-lib-script_dir "$script_dir" caller-script-dir
  # shellcheck source=requirements.sh disable=SC1091
  source "$test_script_dir/requirements.sh"
  assert_equal requirements-script_dir "$script_dir" caller-script-dir
)

echo "PASS: source-isolation tests"
