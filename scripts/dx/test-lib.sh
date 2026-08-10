#!/usr/bin/env bash

# Variables are initialized by this fixture library.
# shellcheck disable=SC2034

sharpen_blade_dx_test_repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)" || return 1
# shellcheck source=shared-bash.sh disable=SC1091
source "$(dirname "${BASH_SOURCE[0]}")/shared-bash.sh" || return 1
sharpen_blade_dx_source_shared codex/launcher/requirements.sh || return 1
mikebd_launcher_require_git || return 1
sharpen_blade_dx_test_shared_bash_root="$(sharpen_blade_dx_shared_bash_root)" || return 1
export MIKEBD_BASH_SCRIPTS_ROOT="$sharpen_blade_dx_test_shared_bash_root"
sharpen_blade_dx_test_tmp_root="$(mktemp -d "${TMPDIR:-/tmp}/sharpen-blade-dx-test.XXXXXX")" || return 1

sharpen_blade_dx_test_cleanup() {
  rm -rf "$sharpen_blade_dx_test_tmp_root"
}

sharpen_blade_dx_test_fail() {
  echo "FAIL: $*" >&2
  exit 1
}

sharpen_blade_dx_test_assert_file_contains() {
  local file="$1"
  local text="$2"

  grep -Fq "$text" "$file" || sharpen_blade_dx_test_fail "expected $text in $file"
}

sharpen_blade_dx_test_assert_symlink() {
  local link_path="$1"
  local expected_source="$2"
  local actual_source

  [ -L "$link_path" ] || sharpen_blade_dx_test_fail "expected symlink: $link_path"
  actual_source="$(readlink "$link_path")"
  [ "$actual_source" = "$expected_source" ] || {
    sharpen_blade_dx_test_fail "symlink source = $actual_source, want $expected_source"
  }
}

sharpen_blade_dx_test_setup_fixture() {
  local branch="${1:-feature/test}"
  local target_name="${2:-secondary worktree}"

  sharpen_blade_dx_test_primary="$sharpen_blade_dx_test_tmp_root/primary"
  mkdir -p "$sharpen_blade_dx_test_primary"
  git -C "$sharpen_blade_dx_test_primary" init -q -b main
  git -C "$sharpen_blade_dx_test_primary" config user.email test@example.invalid
  git -C "$sharpen_blade_dx_test_primary" config user.name "DX Test"
  mkdir -p "$sharpen_blade_dx_test_primary/scripts/dx" "$sharpen_blade_dx_test_primary/.context"
  cp "$sharpen_blade_dx_test_repo_root"/scripts/dx/* "$sharpen_blade_dx_test_primary/scripts/dx/"
  cat >"$sharpen_blade_dx_test_primary/.gitignore" <<'EOF'
/.context/
EOF
  printf 'local context\n' >"$sharpen_blade_dx_test_primary/.context/STATE.md"
  printf 'tracked\n' >"$sharpen_blade_dx_test_primary/README.md"
  git -C "$sharpen_blade_dx_test_primary" add .gitignore README.md scripts
  git -C "$sharpen_blade_dx_test_primary" commit -q -m initial

  sharpen_blade_dx_test_target="$sharpen_blade_dx_test_tmp_root/$target_name"
  git -C "$sharpen_blade_dx_test_primary" worktree add -q -b "$branch" "$sharpen_blade_dx_test_target" HEAD
}

sharpen_blade_dx_test_setup_fake_codex() {
  sharpen_blade_dx_test_add_dir="$sharpen_blade_dx_test_tmp_root/add dir"
  mkdir -p "$sharpen_blade_dx_test_add_dir"
  sharpen_blade_dx_test_config="$sharpen_blade_dx_test_tmp_root/launcher.env"
  cat >"$sharpen_blade_dx_test_config" <<EOF
CODEX_LAUNCHER_ADD_DIRS=("$sharpen_blade_dx_test_add_dir")
CODEX_LAUNCHER_MODEL="test-model"
CODEX_LAUNCHER_REASONING_EFFORT="low"
CODEX_LAUNCHER_USE_RTK="1"
EOF

  sharpen_blade_dx_test_fake="$sharpen_blade_dx_test_tmp_root/fake-codex"
  sharpen_blade_dx_test_fake_output="$sharpen_blade_dx_test_tmp_root/fake-output"
  cat >"$sharpen_blade_dx_test_fake" <<'EOF'
#!/usr/bin/env bash
if [ "${1:-}" = "fork" ]; then
  mkdir -p "$CODEX_HOME/sessions/2026/01/01"
  printf '{"type":"session_meta","payload":{"id":"child-123","forked_from_id":"session-123","cwd":"%s"}}\n' "$PWD" >"$CODEX_HOME/sessions/2026/01/01/child.jsonl"
fi
{
  printf 'USE_RTK=%s\n' "$USE_RTK"
  printf 'CODEX_HOME=%s\n' "$CODEX_HOME"
  printf 'PWD=%s\n' "$PWD"
  printf 'ARGS:'
  printf ' <%s>' "$@"
  printf '\n'
} >"$SHARPEN_BLADE_DX_TEST_FAKE_OUTPUT"
EOF
  chmod 755 "$sharpen_blade_dx_test_fake"
  export SHARPEN_BLADE_DX_TEST_FAKE_OUTPUT="$sharpen_blade_dx_test_fake_output"
}
