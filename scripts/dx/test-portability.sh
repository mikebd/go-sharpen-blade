#!/usr/bin/env bash

# Variables are initialized by test-lib.sh.
# shellcheck disable=SC2154

set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
# shellcheck source=test-lib.sh disable=SC1091
source "$script_dir/test-lib.sh"
trap 'sharpen_blade_dx_test_cleanup' EXIT

sharpen_blade_dx_test_setup_fixture

for direct_script in \
  codex \
  launcher-lib.sh \
  launcher-session.sh \
  new-worktree-launcher.sh \
  requirements.sh \
  setup-worktree-links.sh \
  shared-bash.sh; do
  if grep -E 'declare[[:space:]]+-A|mapfile|readarray' "$sharpen_blade_dx_test_repo_root/scripts/dx/$direct_script" >/dev/null; then
    sharpen_blade_dx_test_fail "$direct_script contains a Bash-4-only construct"
  fi
  if grep -F '< <(' "$sharpen_blade_dx_test_repo_root/scripts/dx/$direct_script" >/dev/null; then
    sharpen_blade_dx_test_fail "$direct_script contains process substitution"
  fi
  bash -n "$sharpen_blade_dx_test_repo_root/scripts/dx/$direct_script"
done

launcher="$sharpen_blade_dx_test_tmp_root/codex-portable"
generated_target="$sharpen_blade_dx_test_tmp_root/generated portable"
(cd "$sharpen_blade_dx_test_primary" && "$sharpen_blade_dx_test_primary/scripts/dx/new-worktree-launcher.sh" \
  --worktree-dir "$generated_target" \
  --branch feature/portable \
  --from HEAD \
  --launcher "$launcher") >/dev/null

fake_bin="$sharpen_blade_dx_test_tmp_root/fake-bin"
mkdir -p "$fake_bin"
real_stat="$(command -v stat)"
cat >"$fake_bin/stat" <<'EOF'
#!/usr/bin/env bash
if [ "${1:-}" = "-c" ]; then
  exit 1
fi
if [ "${1:-}" = "-f" ] && [ "${2:-}" = "%Lp" ]; then
  printf '%s\n' "$("$REAL_STAT" -c '%a' "$3")"
  exit 0
fi
exec "$REAL_STAT" "$@"
EOF
chmod 755 "$fake_bin/stat"

REAL_STAT="$real_stat" PATH="$fake_bin:$PATH" \
  "$sharpen_blade_dx_test_primary/scripts/dx/launcher-session.sh" pin --launcher "$launcher" --session-id session-123
sharpen_blade_dx_test_assert_file_contains "$launcher" "default_session_id=session-123"

echo "PASS: portability tests"
