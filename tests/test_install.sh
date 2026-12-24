#!/usr/bin/env bash
set -euo pipefail

# Automated test suite for install.sh (local + simulated curl | bash remote mode)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
INSTALLER="${REPO_ROOT}/install.sh"

WORK_ROOT="$(mktemp -d)"
cleanup() {
  rm -rf "${WORK_ROOT}"
}
trap cleanup EXIT

pass() { printf "  ✓ %s\n" "$1"; }
fail() { printf "  ✗ %s\n" "$1" >&2; exit 1; }

assert_eq() {
  local expected="$1" actual="$2" msg="$3"
  [[ "${expected}" == "${actual}" ]] || fail "${msg} (expected=${expected}, actual=${actual})"
}

printf "Running CCFK installer test suite...\n"

# 1. --dry-run writes zero files
mkdir -p "${WORK_ROOT}/dry"
"${INSTALLER}" --all --dry-run --target "${WORK_ROOT}/dry" >/dev/null
assert_eq "0" "$(find "${WORK_ROOT}/dry" -mindepth 1 | wc -l | tr -d ' ')" "--dry-run must write 0 files"
pass "1. Local --dry-run writes 0 files"

# 2. Modular installs: --skills, --docs, --routines + tailored next steps
mkdir -p "${WORK_ROOT}/mod"
docs_out="$("${INSTALLER}" --docs --target "${WORK_ROOT}/mod")"
assert_eq "3" "$(find "${WORK_ROOT}/mod/docs" -name '*.md' | wc -l | tr -d ' ')" "--docs installs 3 files"
[[ ! -d "${WORK_ROOT}/mod/.claude/skills" ]] || fail "--docs must not create skills dir"
if printf "%s" "${docs_out}" | grep -q "/prune-context"; then
  fail "--docs-only Next steps must not mention /prune-context"
fi

skills_out="$("${INSTALLER}" --skills --target "${WORK_ROOT}/mod")"
assert_eq "6" "$(find "${WORK_ROOT}/mod/.claude/skills" -name 'SKILL.md' | wc -l | tr -d ' ')" "--skills installs 6 files"
[[ -f "${WORK_ROOT}/mod/.claude/skills/verify-bootstrap/SKILL.md" ]] || fail "verify-bootstrap skill missing"
[[ ! -e "${WORK_ROOT}/mod/.claude/skills/verify" ]] || fail "verify path must not collide with built-in /verify"
printf "%s" "${skills_out}" | grep -q "/prune-context --audit-only" || fail "Next steps should recommend /prune-context --audit-only"

"${INSTALLER}" --routines --target "${WORK_ROOT}/mod" >/dev/null
assert_eq "7" "$(find "${WORK_ROOT}/mod/.claude/routines" -name '*.md' | wc -l | tr -d ' ')" "--routines installs 7 files"

# Re-run when everything is unchanged -> 0 installed -> no Next steps
noop_out="$("${INSTALLER}" --all --target "${WORK_ROOT}/mod")"
if printf "%s" "${noop_out}" | grep -q "Next steps:"; then
  fail "0 installed files must not print Next steps"
fi
pass "2. Modular --skills (6), --docs (3), --routines (7) + tailored Next steps"

# 3. Simulated curl | bash remote tarball mode (--all AND --dry-run + TMP_DIR cleanup)
TARBALL_STAGE="${WORK_ROOT}/tarball-stage"
mkdir -p "${TARBALL_STAGE}/ClaudeCodeFieldKit-main"
cp -R "${REPO_ROOT}/skills" "${REPO_ROOT}/docs" "${REPO_ROOT}/routines" "${TARBALL_STAGE}/ClaudeCodeFieldKit-main/"
TARBALL_FILE="${WORK_ROOT}/ccfk-test.tar.gz"
tar -czf "${TARBALL_FILE}" -C "${TARBALL_STAGE}" "ClaudeCodeFieldKit-main"

mkdir -p "${WORK_ROOT}/remote-dry" "${WORK_ROOT}/remote-full" "${WORK_ROOT}/remote-tmp"

# Dry-run over piped bash with custom TMPDIR so we can prove TMP_DIR cleanup!
TMPDIR="${WORK_ROOT}/remote-tmp" CCFK_TARBALL_URL="file://${TARBALL_FILE}"   bash -s -- --all --dry-run --target "${WORK_ROOT}/remote-dry" < "${INSTALLER}" >/dev/null
assert_eq "0" "$(find "${WORK_ROOT}/remote-dry" -mindepth 1 | wc -l | tr -d ' ')" "remote --dry-run writes 0 files"
assert_eq "0" "$(find "${WORK_ROOT}/remote-tmp" -mindepth 1 | wc -l | tr -d ' ')" "remote --dry-run cleans up TMP_DIR"

# Full remote install over piped bash
TMPDIR="${WORK_ROOT}/remote-tmp" CCFK_TARBALL_URL="file://${TARBALL_FILE}"   bash -s -- --all --target "${WORK_ROOT}/remote-full" < "${INSTALLER}" >/dev/null
# 16 installed files + 1 manifest (.claude/.ccfk-manifest.tsv) = 17 files
assert_eq "17" "$(find "${WORK_ROOT}/remote-full" -type f | wc -l | tr -d ' ')" "remote --all installs 16 files + manifest"
assert_eq "0" "$(find "${WORK_ROOT}/remote-tmp" -mindepth 1 | wc -l | tr -d ' ')" "remote --all cleans up TMP_DIR"
pass "3. Simulated curl | bash remote tarball mode (--dry-run, --all, and TMP_DIR cleanup)"

# 4. Pre-existing user files skipped on install AND preserved on --uninstall
mkdir -p "${WORK_ROOT}/preexist/docs" "${WORK_ROOT}/preexist/.claude/skills/verify-bootstrap"
printf "MY OWN SECURITY POLICY\n" > "${WORK_ROOT}/preexist/docs/SECURITY.md"
printf "MY OWN SKILL\n" > "${WORK_ROOT}/preexist/.claude/skills/verify-bootstrap/SKILL.md"

"${INSTALLER}" --all --target "${WORK_ROOT}/preexist" >/dev/null
grep -q "MY OWN SECURITY POLICY" "${WORK_ROOT}/preexist/docs/SECURITY.md" || fail "Pre-existing SECURITY.md was overwritten"
grep -q "MY OWN SKILL" "${WORK_ROOT}/preexist/.claude/skills/verify-bootstrap/SKILL.md" || fail "Pre-existing skill was overwritten"

"${INSTALLER}" --uninstall --target "${WORK_ROOT}/preexist" >/dev/null
grep -q "MY OWN SECURITY POLICY" "${WORK_ROOT}/preexist/docs/SECURITY.md" || fail "--uninstall deleted pre-existing SECURITY.md!"
grep -q "MY OWN SKILL" "${WORK_ROOT}/preexist/.claude/skills/verify-bootstrap/SKILL.md" || fail "--uninstall deleted pre-existing skill!"
[[ ! -f "${WORK_ROOT}/preexist/docs/PRODUCT.md" ]] || fail "--uninstall did not remove CCFK-installed PRODUCT.md"
[[ ! -d "${WORK_ROOT}/preexist/.claude/routines" ]] || fail "--uninstall did not remove CCFK-installed routines"
pass "4. Pre-existing user files skipped on install AND preserved on --uninstall"

# 5. User-modified CCFK file skipped on --uninstall without --force; backed up & removed with --force
mkdir -p "${WORK_ROOT}/modified"
"${INSTALLER}" --all --target "${WORK_ROOT}/modified" >/dev/null
printf "\nTeam customized product principles\n" >> "${WORK_ROOT}/modified/docs/PRODUCT.md"

"${INSTALLER}" --uninstall --docs --target "${WORK_ROOT}/modified" >/dev/null
grep -q "Team customized product principles" "${WORK_ROOT}/modified/docs/PRODUCT.md" || fail "--uninstall without --force deleted user-modified PRODUCT.md"
[[ ! -f "${WORK_ROOT}/modified/docs/DESIGN.md" ]] || fail "--uninstall --docs should remove unmodified DESIGN.md"
[[ -f "${WORK_ROOT}/modified/.claude/skills/prune-context/SKILL.md" ]] || fail "--uninstall --docs must not touch skills"
[[ -f "${WORK_ROOT}/modified/.claude/routines/README.md" ]] || fail "--uninstall --docs must not touch routines"

"${INSTALLER}" --uninstall --docs --force --target "${WORK_ROOT}/modified" >/dev/null
[[ ! -f "${WORK_ROOT}/modified/docs/PRODUCT.md" ]] || fail "--uninstall --force did not remove modified PRODUCT.md"
bak_mod="$(find "${WORK_ROOT}/modified" -maxdepth 1 -type d -name '.ccfk-backup-*' | head -n 1)"
[[ -n "${bak_mod}" ]] || fail "--uninstall --force did not create backup dir"
grep -q "Team customized product principles" "${bak_mod}/docs/PRODUCT.md" || fail "Backup missing user-modified content"
pass "5. User-modified CCFK file skipped on --uninstall, backed up & removed with --force"

# 6. Module-scoped --uninstall --skills removes ONLY skills, keeping docs & routines intact
mkdir -p "${WORK_ROOT}/scoped"
"${INSTALLER}" --all --target "${WORK_ROOT}/scoped" >/dev/null
"${INSTALLER}" --uninstall --skills --target "${WORK_ROOT}/scoped" >/dev/null
[[ ! -d "${WORK_ROOT}/scoped/.claude/skills" ]] || fail "--uninstall --skills did not remove skills dir"
assert_eq "3" "$(find "${WORK_ROOT}/scoped/docs" -name '*.md' | wc -l | tr -d ' ')" "--uninstall --skills must preserve docs"
assert_eq "7" "$(find "${WORK_ROOT}/scoped/.claude/routines" -name '*.md' | wc -l | tr -d ' ')" "--uninstall --skills must preserve routines"
[[ -f "${WORK_ROOT}/scoped/.claude/.ccfk-manifest.tsv" ]] || fail "Manifest must remain for still-installed modules"
pass "6. Module-scoped --uninstall --skills removes only skills"

# 7. Two --force runs in same second produce distinct backup dirs; identical files are NOT backed up
mkdir -p "${WORK_ROOT}/force"
"${INSTALLER}" --docs --target "${WORK_ROOT}/force" >/dev/null

# Identical file with --force should NOT create a backup
"${INSTALLER}" --docs --force --target "${WORK_ROOT}/force" >/dev/null
assert_eq "0" "$(find "${WORK_ROOT}/force" -maxdepth 1 -type d -name '.ccfk-backup-*' | wc -l | tr -d ' ')" "Identical files must not create backups"

# Two modified --force runs back-to-back in same second -> 2 distinct backup dirs (different PIDs)
printf "EDIT_ONE\n" >> "${WORK_ROOT}/force/docs/PRODUCT.md"
"${INSTALLER}" --docs --force --target "${WORK_ROOT}/force" >/dev/null
printf "EDIT_TWO\n" >> "${WORK_ROOT}/force/docs/PRODUCT.md"
"${INSTALLER}" --docs --force --target "${WORK_ROOT}/force" >/dev/null
bak_count="$(find "${WORK_ROOT}/force" -maxdepth 1 -type d -name '.ccfk-backup-*' | wc -l | tr -d ' ')"
assert_eq "2" "${bak_count}" "Two --force runs must produce 2 distinct backup directories"
pass "7. Collision-free backups on rapid --force runs + zero backup for identical files"

printf "\nAll 7 installer test groups passed.\n"
