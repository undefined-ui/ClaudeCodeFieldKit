#!/usr/bin/env bash
set -euo pipefail

# Claude Code Field Kit (CCFK) Installer
# https://github.com/undefined-ui/ClaudeCodeFieldKit
#
# Supports local execution (./install.sh) and remote piped execution:
#   curl -fsSL https://raw.githubusercontent.com/undefined-ui/ClaudeCodeFieldKit/main/install.sh | bash -s -- --all

readonly CCFK_REPO="${CCFK_REPO:-undefined-ui/ClaudeCodeFieldKit}"
readonly CCFK_REF="${CCFK_REF:-main}"

readonly CCFK_SKILLS=(
  "verify"
  "prune-context"
  "init-principles"
  "optimize-target"
  "pr-steward"
  "explain-codebase"
)

readonly CCFK_DOCS=(
  "PRODUCT.md"
  "DESIGN.md"
  "SECURITY.md"
)

readonly CCFK_ROUTINES=(
  "README.md"
  "01-dead-code-cleanup.md"
  "02-flaky-tests-root-cause.md"
  "03-inline-shipped-flags.md"
  "04-fuzz-and-crash-hunt.md"
  "05-docs-drift-sync.md"
  "06-weekly-perf-target.md"
)

# Formatting (respects NO_COLOR and non-TTY stdout)
if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
  BOLD=$'\033[1m'
  DIM=$'\033[2m'
  GREEN=$'\033[32m'
  YELLOW=$'\033[33m'
  RED=$'\033[31m'
  CYAN=$'\033[36m'
  RESET=$'\033[0m'
else
  BOLD="" DIM="" GREEN="" YELLOW="" RED="" CYAN="" RESET=""
fi

log_info() { printf "%s[ccfk]%s %s\n" "${CYAN}" "${RESET}" "$1"; }
log_ok()   { printf "%s  ✓%s %s\n" "${GREEN}" "${RESET}" "$1"; }
log_skip() { printf "%s  •%s %s\n" "${YELLOW}" "${RESET}" "$1"; }
log_warn() { printf "%s[warn]%s %s\n" "${YELLOW}" "${RESET}" "$1" >&2; }
log_err()  { printf "%s[error]%s %s\n" "${RED}" "${RESET}" "$1" >&2; }

usage() {
  cat <<EOF
${BOLD}Claude Code Field Kit (CCFK) Installer${RESET}

Usage:
  ./install.sh [OPTIONS]

Module Selection:
  --all             Install skills, docs templates, and weekly routines
  --skills          Install 6 skills into <target>/.claude/skills/
  --docs            Install PRODUCT.md, DESIGN.md, SECURITY.md into <target>/docs/
  --routines        Install 6 weekly routine prompts into <target>/.claude/routines/

Options:
  --target <dir>    Target repository directory (default: current directory)
  --dry-run         Preview actions without writing or deleting any files
  --force           Overwrite existing files (backs up originals to .ccfk-backup-<timestamp>/)
  --uninstall       Remove CCFK-installed files from <target> (preserves unrelated user files)
  -h, --help        Show this help message

Examples:
  ./install.sh --all
  ./install.sh --skills --docs --target ~/code/my-app
  ./install.sh --all --dry-run
  ./install.sh --skills --force
  ./install.sh --uninstall --target ~/code/my-app

Remote one-liner:
  curl -fsSL https://raw.githubusercontent.com/${CCFK_REPO}/${CCFK_REF}/install.sh | bash -s -- --all
EOF
}

# Parsed state
DO_SKILLS=0
DO_DOCS=0
DO_ROUTINES=0
DO_UNINSTALL=0
DRY_RUN=0
FORCE=0
TARGET_DIR="."

while [[ $# -gt 0 ]]; do
  case "$1" in
    --all)
      DO_SKILLS=1
      DO_DOCS=1
      DO_ROUTINES=1
      shift
      ;;
    --skills)
      DO_SKILLS=1
      shift
      ;;
    --docs)
      DO_DOCS=1
      shift
      ;;
    --routines)
      DO_ROUTINES=1
      shift
      ;;
    --target)
      if [[ $# -lt 2 || -z "$2" ]]; then
        log_err "--target requires a directory argument"
        exit 1
      fi
      TARGET_DIR="$2"
      shift 2
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --force)
      FORCE=1
      shift
      ;;
    --uninstall)
      DO_UNINSTALL=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      log_err "Unknown option: $1"
      printf "\n" >&2
      usage >&2
      exit 1
      ;;
  esac
done

# Interactive menu when no module flag is given in a TTY
if [[ $DO_SKILLS -eq 0 && $DO_DOCS -eq 0 && $DO_ROUTINES -eq 0 && $DO_UNINSTALL -eq 0 ]]; then
  if [[ -t 0 ]]; then
    printf "%sClaude Code Field Kit (CCFK)%s — Select what to install into %s%s%s:\n" "${BOLD}" "${RESET}" "${CYAN}" "${TARGET_DIR}" "${RESET}"
    printf "  1) Everything (skills + docs + routines) [recommended]\n"
    printf "  2) Skills only (.claude/skills/)\n"
    printf "  3) Skills + Principle docs (.claude/skills/ + docs/)\n"
    printf "  4) Weekly routines only (.claude/routines/)\n"
    printf "  5) Cancel\n"
    printf "Choice [1-5]: "
    read -r choice
    case "${choice}" in
      1) DO_SKILLS=1; DO_DOCS=1; DO_ROUTINES=1 ;;
      2) DO_SKILLS=1 ;;
      3) DO_SKILLS=1; DO_DOCS=1 ;;
      4) DO_ROUTINES=1 ;;
      5|"") log_info "Cancelled."; exit 0 ;;
      *) log_err "Invalid choice: ${choice}"; exit 1 ;;
    esac
  else
    log_err "No module selected in non-interactive mode. Pass --all, --skills, --docs, --routines, or --uninstall."
    exit 1
  fi
fi

# Validate target directory
if [[ ! -d "${TARGET_DIR}" ]]; then
  log_err "Target directory does not exist: ${TARGET_DIR}"
  exit 1
fi
TARGET_DIR="$(cd "${TARGET_DIR}" && pwd)"

# Temp directory management for remote fetch
TMP_DIR=""
cleanup() {
  if [[ -n "${TMP_DIR}" && -d "${TMP_DIR}" ]]; then
    rm -rf "${TMP_DIR}"
  fi
}
trap cleanup EXIT

resolve_source_dir() {
  local script_path="${BASH_SOURCE[0]:-}"
  if [[ -n "${script_path}" && -f "${script_path}" ]]; then
    local script_dir
    script_dir="$(cd "$(dirname "${script_path}")" && pwd)"
    if [[ -d "${script_dir}/skills" && -d "${script_dir}/docs" && -d "${script_dir}/routines" ]]; then
      printf "%s" "${script_dir}"
      return 0
    fi
  fi

  # Remote execution fallback: fetch repository tarball
  if ! command -v curl >/dev/null 2>&1; then
    log_err "curl is required for remote installation."
    exit 1
  fi
  if ! command -v tar >/dev/null 2>&1; then
    log_err "tar is required for remote installation."
    exit 1
  fi

  TMP_DIR="$(mktemp -d)"
  local tarball_url="https://github.com/${CCFK_REPO}/archive/refs/heads/${CCFK_REF}.tar.gz"
  log_info "Downloading ${CCFK_REPO}@${CCFK_REF}..."
  if ! curl -fsSL "${tarball_url}" | tar -xz -C "${TMP_DIR}"; then
    log_err "Failed to download or extract ${tarball_url}"
    exit 1
  fi

  local extracted
  extracted="$(find "${TMP_DIR}" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
  if [[ -z "${extracted}" || ! -d "${extracted}/skills" ]]; then
    log_err "Downloaded archive did not contain expected CCFK layout."
    exit 1
  fi
  printf "%s" "${extracted}"
}

# Backup directory (created lazily on first overwrite with --force)
BACKUP_TS="$(date +%Y%m%d-%H%M%S)"
BACKUP_ROOT="${TARGET_DIR}/.ccfk-backup-${BACKUP_TS}"
BACKUP_USED=0

INSTALLED_COUNT=0
SKIPPED_COUNT=0
BACKED_UP_COUNT=0
REMOVED_COUNT=0

install_file() {
  local src="$1"
  local rel_dest="$2"
  local dest="${TARGET_DIR}/${rel_dest}"

  if [[ -e "${dest}" ]]; then
    if [[ $FORCE -eq 0 ]]; then
      log_skip "Exists (skipped, use --force to overwrite): ${rel_dest}"
      SKIPPED_COUNT=$((SKIPPED_COUNT + 1))
      return 0
    fi

    if [[ $DRY_RUN -eq 1 ]]; then
      log_ok "[dry-run] Would back up & overwrite: ${rel_dest} -> .ccfk-backup-${BACKUP_TS}/${rel_dest}"
      BACKED_UP_COUNT=$((BACKED_UP_COUNT + 1))
      INSTALLED_COUNT=$((INSTALLED_COUNT + 1))
      return 0
    fi

    local backup_dest="${BACKUP_ROOT}/${rel_dest}"
    mkdir -p "$(dirname "${backup_dest}")"
    cp -p "${dest}" "${backup_dest}"
    BACKUP_USED=1
    BACKED_UP_COUNT=$((BACKED_UP_COUNT + 1))
    cp "${src}" "${dest}"
    log_ok "Overwrote (backed up original): ${rel_dest}"
    INSTALLED_COUNT=$((INSTALLED_COUNT + 1))
    return 0
  fi

  if [[ $DRY_RUN -eq 1 ]]; then
    log_ok "[dry-run] Would install: ${rel_dest}"
    INSTALLED_COUNT=$((INSTALLED_COUNT + 1))
    return 0
  fi

  mkdir -p "$(dirname "${dest}")"
  cp "${src}" "${dest}"
  log_ok "Installed: ${rel_dest}"
  INSTALLED_COUNT=$((INSTALLED_COUNT + 1))
}

remove_file_if_present() {
  local rel_path="$1"
  local full_path="${TARGET_DIR}/${rel_path}"
  if [[ -f "${full_path}" ]]; then
    if [[ $DRY_RUN -eq 1 ]]; then
      log_ok "[dry-run] Would remove: ${rel_path}"
    else
      rm -f "${full_path}"
      log_ok "Removed: ${rel_path}"
    fi
    REMOVED_COUNT=$((REMOVED_COUNT + 1))
  fi
}

prune_empty_dir() {
  local rel_dir="$1"
  local full_dir="${TARGET_DIR}/${rel_dir}"
  if [[ -d "${full_dir}" ]]; then
    if [[ $DRY_RUN -eq 0 ]]; then
      rmdir "${full_dir}" 2>/dev/null || true
    fi
  fi
}

# Handle uninstall
if [[ $DO_UNINSTALL -eq 1 ]]; then
  log_info "Uninstalling CCFK files from ${TARGET_DIR}$([[ $DRY_RUN -eq 1 ]] && printf ' (dry-run)' || true)..."

  for skill in "${CCFK_SKILLS[@]}"; do
    remove_file_if_present ".claude/skills/${skill}/SKILL.md"
    prune_empty_dir ".claude/skills/${skill}"
  done
  prune_empty_dir ".claude/skills"

  for doc in "${CCFK_DOCS[@]}"; do
    remove_file_if_present "docs/${doc}"
  done
  prune_empty_dir "docs"

  for routine in "${CCFK_ROUTINES[@]}"; do
    remove_file_if_present ".claude/routines/${routine}"
  done
  prune_empty_dir ".claude/routines"
  prune_empty_dir ".claude"

  log_info "Uninstall complete: ${REMOVED_COUNT} file(s) $([[ $DRY_RUN -eq 1 ]] && printf 'would be removed' || printf 'removed'). Unrelated files were left untouched."
  exit 0
fi

# Handle install
SRC_DIR="$(resolve_source_dir)"

log_info "Installing Claude Code Field Kit into ${TARGET_DIR}$([[ $DRY_RUN -eq 1 ]] && printf ' (dry-run)' || true)..."

if [[ $DO_SKILLS -eq 1 ]]; then
  for skill in "${CCFK_SKILLS[@]}"; do
    install_file "${SRC_DIR}/skills/${skill}/SKILL.md" ".claude/skills/${skill}/SKILL.md"
  done
fi

if [[ $DO_DOCS -eq 1 ]]; then
  for doc in "${CCFK_DOCS[@]}"; do
    install_file "${SRC_DIR}/docs/${doc}" "docs/${doc}"
  done
fi

if [[ $DO_ROUTINES -eq 1 ]]; then
  for routine in "${CCFK_ROUTINES[@]}"; do
    install_file "${SRC_DIR}/routines/${routine}" ".claude/routines/${routine}"
  done
fi

printf "\n"
if [[ $DRY_RUN -eq 1 ]]; then
  log_info "Dry-run summary: ${INSTALLED_COUNT} file(s) would be installed, ${SKIPPED_COUNT} skipped, ${BACKED_UP_COUNT} backed up."
else
  log_info "Done: ${INSTALLED_COUNT} file(s) installed, ${SKIPPED_COUNT} skipped."
  if [[ $BACKUP_USED -eq 1 ]]; then
    log_info "Original overwritten files backed up to: .ccfk-backup-${BACKUP_TS}/"
  fi
  printf "%sNext steps:%s\n" "${BOLD}" "${RESET}"
  printf "  1. Open Claude Code in this repo and run %s/prune-context%s to audit bloated scaffolding.\n" "${CYAN}" "${RESET}"
  printf "  2. Run %s/verify bootstrap%s so Claude discovers how to test your app end-to-end without mocks.\n" "${CYAN}" "${RESET}"
  printf "  3. Run %s/init-principles%s to tailor docs/PRODUCT.md, DESIGN.md, and SECURITY.md to your codebase.\n" "${CYAN}" "${RESET}"
fi
