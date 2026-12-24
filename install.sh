#!/usr/bin/env bash
set -euo pipefail

# Claude Code Field Kit (CCFK) Installer
# https://github.com/undefined-ui/ClaudeCodeFieldKit
#
# Supports local execution (./install.sh) and remote piped execution:
#   curl -fsSL https://raw.githubusercontent.com/undefined-ui/ClaudeCodeFieldKit/main/install.sh | bash -s -- --all

readonly CCFK_REPO="${CCFK_REPO:-undefined-ui/ClaudeCodeFieldKit}"
readonly CCFK_REF="${CCFK_REF:-main}"
readonly CCFK_TARBALL_URL="${CCFK_TARBALL_URL:-}"
readonly MANIFEST_REL=".claude/.ccfk-manifest.tsv"

readonly CCFK_SKILLS=(
  "verify-bootstrap"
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
  GREEN=$'\033[32m'
  YELLOW=$'\033[33m'
  RED=$'\033[31m'
  CYAN=$'\033[36m'
  RESET=$'\033[0m'
else
  BOLD="" GREEN="" YELLOW="" RED="" CYAN="" RESET=""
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
  --all             Install (or uninstall) skills, docs templates, and weekly routines
  --skills          Select 6 skills (.claude/skills/)
  --docs            Select PRODUCT.md, DESIGN.md, SECURITY.md (docs/)
  --routines        Select 6 weekly routine prompts (.claude/routines/)

Options:
  --target <dir>    Target repository directory (default: current directory)
  --dry-run         Preview actions without writing or deleting any files
  --force           Overwrite existing files on install, or remove user-modified files on
                    --uninstall (always backs up originals to .ccfk-backup-<timestamp>-<pid>/)
  --uninstall       Safely remove CCFK-tracked files from <target> (respects module flags;
                    skips pre-existing and user-modified files unless --force is passed)
  -h, --help        Show this help message

Examples:
  ./install.sh --all
  ./install.sh --skills --docs --target ~/code/my-app
  ./install.sh --all --dry-run
  ./install.sh --skills --force
  ./install.sh --uninstall --skills --target ~/code/my-app

Remote one-liner (pass CCFK_REF to bash, not curl, and fetch install.sh from the same ref):
  curl -fsSL https://raw.githubusercontent.com/${CCFK_REPO}/main/install.sh | bash -s -- --all
  curl -fsSL https://raw.githubusercontent.com/${CCFK_REPO}/v1.0.1/install.sh | CCFK_REF=v1.0.1 bash -s -- --all
EOF
}

# Portable LF-normalized SHA-256 helper (handles Windows core.autocrlf=true cleanly)
file_sha256() {
  local path="$1"
  if command -v sha256sum >/dev/null 2>&1; then
    tr -d '\r' < "${path}" | sha256sum | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    tr -d '\r' < "${path}" | shasum -a 256 | awk '{print $1}'
  elif command -v python3 >/dev/null 2>&1; then
    python3 -c 'import hashlib,sys; data=open(sys.argv[1],"rb").read().replace(b"\r",b""); print(hashlib.sha256(data).hexdigest())' "${path}"
  else
    log_err "No SHA-256 tool found (need sha256sum, shasum, or python3)."
    exit 1
  fi
}

# Strict allowlist validator for manifest paths (prevents path traversal / arbitrary deletion)
is_allowed_ccfk_path() {
  local mod="$1"
  local rel="$2"
  local item

  if [[ -z "${rel}" || "${rel}" == /* || "${rel}" == *".."* || "${rel}" == *"\\"* ]]; then
    return 1
  fi

  case "${mod}" in
    skills)
      for item in "${CCFK_SKILLS[@]}"; do
        if [[ "${rel}" == ".claude/skills/${item}/SKILL.md" ]]; then
          return 0
        fi
      done
      ;;
    docs)
      for item in "${CCFK_DOCS[@]}"; do
        if [[ "${rel}" == "docs/${item}" ]]; then
          return 0
        fi
      done
      ;;
    routines)
      for item in "${CCFK_ROUTINES[@]}"; do
        if [[ "${rel}" == ".claude/routines/${item}" ]]; then
          return 0
        fi
      done
      ;;
  esac

  return 1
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

# Interactive menu when no module flag is given in a TTY (and not uninstalling)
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

# On --uninstall with no explicit module flags, uninstall all modules
if [[ $DO_UNINSTALL -eq 1 && $DO_SKILLS -eq 0 && $DO_DOCS -eq 0 && $DO_ROUTINES -eq 0 ]]; then
  DO_SKILLS=1
  DO_DOCS=1
  DO_ROUTINES=1
fi

# Validate target directory
if [[ ! -d "${TARGET_DIR}" ]]; then
  log_err "Target directory does not exist: ${TARGET_DIR}"
  exit 1
fi
TARGET_DIR="$(cd "${TARGET_DIR}" && pwd)"
MANIFEST_PATH="${TARGET_DIR}/${MANIFEST_REL}"

# Temp directory management (always mutated in parent process so trap cleans it up)
TMP_DIR=""
SRC_DIR=""
cleanup() {
  if [[ -n "${TMP_DIR}" && -d "${TMP_DIR}" ]]; then
    rm -rf "${TMP_DIR}"
  fi
}
trap cleanup EXIT

# Resolves SRC_DIR directly in parent scope; logs to stderr so stdout stays clean.
resolve_source_dir() {
  local script_path="${BASH_SOURCE[0]:-}"
  if [[ -n "${script_path}" && -f "${script_path}" ]]; then
    local script_dir
    script_dir="$(cd "$(dirname "${script_path}")" && pwd)"
    if [[ -d "${script_dir}/skills" && -d "${script_dir}/docs" && -d "${script_dir}/routines" ]]; then
      SRC_DIR="${script_dir}"
      return 0
    fi
  fi

  # Remote execution fallback: fetch repository tarball (works for branches, tags, and commit SHAs)
  if ! command -v curl >/dev/null 2>&1; then
    log_err "curl is required for remote installation."
    exit 1
  fi
  if ! command -v tar >/dev/null 2>&1; then
    log_err "tar is required for remote installation."
    exit 1
  fi

  TMP_DIR="$(mktemp -d)"
  local tarball_url
  if [[ -n "${CCFK_TARBALL_URL}" ]]; then
    tarball_url="${CCFK_TARBALL_URL}"
  else
    tarball_url="https://github.com/${CCFK_REPO}/archive/${CCFK_REF}.tar.gz"
  fi

  printf "%s[ccfk]%s Downloading %s...\n" "${CYAN}" "${RESET}" "${tarball_url}" >&2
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
  SRC_DIR="${extracted}"
}

# Unique, collision-free backup directory (lazily created on first backup)
BACKUP_ROOT=""
BACKUP_NAME=""
BACKUP_USED=0

init_backup_root() {
  if [[ -n "${BACKUP_ROOT}" ]]; then
    return 0
  fi
  local ts
  ts="$(date +%Y%m%d-%H%M%S)"
  local base_name=".ccfk-backup-${ts}-$$"
  local candidate="${TARGET_DIR}/${base_name}"
  local suffix=1
  while [[ -e "${candidate}" ]]; do
    candidate="${TARGET_DIR}/${base_name}-${suffix}"
    suffix=$((suffix + 1))
  done
  BACKUP_ROOT="${candidate}"
  BACKUP_NAME="$(basename "${candidate}")"
}

backup_existing_file() {
  local rel_path="$1"
  local full_path="${TARGET_DIR}/${rel_path}"
  init_backup_root
  if [[ $DRY_RUN -eq 1 ]]; then
    return 0
  fi
  local backup_dest="${BACKUP_ROOT}/${rel_path}"
  mkdir -p "$(dirname "${backup_dest}")"
  cp -p "${full_path}" "${backup_dest}"
  BACKUP_USED=1
}

# Manifest helpers (TSV: sha256 <TAB> module <TAB> relpath)
get_manifest_sha() {
  local rel="$1"
  if [[ ! -f "${MANIFEST_PATH}" ]]; then
    return 0
  fi
  tr -d '\r' < "${MANIFEST_PATH}" | awk -F'\t' -v p="${rel}" '$3 == p { print $1; exit }'
}

record_manifest_entry() {
  local sha="$1"
  local mod="$2"
  local rel="$3"
  mkdir -p "$(dirname "${MANIFEST_PATH}")"
  local tmp_manifest
  tmp_manifest="$(mktemp)"
  if [[ -f "${MANIFEST_PATH}" ]]; then
    tr -d '\r' < "${MANIFEST_PATH}" | awk -F'\t' -v p="${rel}" '$3 != p { print }' > "${tmp_manifest}"
  fi
  printf "%s\t%s\t%s\n" "${sha}" "${mod}" "${rel}" >> "${tmp_manifest}"
  mv "${tmp_manifest}" "${MANIFEST_PATH}"
}

module_selected() {
  local mod="$1"
  case "${mod}" in
    skills)   [[ $DO_SKILLS -eq 1 ]] ;;
    docs)     [[ $DO_DOCS -eq 1 ]] ;;
    routines) [[ $DO_ROUTINES -eq 1 ]] ;;
    *)        return 1 ;;
  esac
}

prune_empty_dir() {
  local rel_dir="$1"
  local full_dir="${TARGET_DIR}/${rel_dir}"
  if [[ -d "${full_dir}" && $DRY_RUN -eq 0 ]]; then
    rmdir "${full_dir}" 2>/dev/null || true
  fi
}

INSTALLED_COUNT=0
UPDATED_COUNT=0
UNCHANGED_COUNT=0
SKIPPED_COUNT=0
BACKED_UP_COUNT=0
REMOVED_COUNT=0
MODIFIED_SKIPPED_COUNT=0
REJECTED_COUNT=0

install_file() {
  local mod="$1"
  local src="$2"
  local rel_dest="$3"
  local dest="${TARGET_DIR}/${rel_dest}"
  local src_sha
  src_sha="$(file_sha256 "${src}")"

  if [[ -e "${dest}" ]]; then
    local dest_sha
    dest_sha="$(file_sha256 "${dest}")"
    if [[ "${src_sha}" == "${dest_sha}" ]]; then
      if [[ $DRY_RUN -eq 0 ]]; then
        record_manifest_entry "${src_sha}" "${mod}" "${rel_dest}"
      fi
      log_skip "Unchanged (skipped): ${rel_dest}"
      UNCHANGED_COUNT=$((UNCHANGED_COUNT + 1))
      return 0
    fi

    local recorded_sha
    recorded_sha="$(get_manifest_sha "${rel_dest}")"
    if [[ -n "${recorded_sha}" && "${dest_sha}" == "${recorded_sha}" ]]; then
      if [[ $DRY_RUN -eq 1 ]]; then
        log_ok "[dry-run] Would update: ${rel_dest}"
        UPDATED_COUNT=$((UPDATED_COUNT + 1))
        return 0
      fi
      cp "${src}" "${dest}"
      record_manifest_entry "${src_sha}" "${mod}" "${rel_dest}"
      log_ok "Updated: ${rel_dest}"
      UPDATED_COUNT=$((UPDATED_COUNT + 1))
      return 0
    fi

    if [[ $FORCE -eq 0 ]]; then
      log_skip "Exists (skipped, use --force to overwrite): ${rel_dest}"
      SKIPPED_COUNT=$((SKIPPED_COUNT + 1))
      return 0
    fi

    init_backup_root
    if [[ $DRY_RUN -eq 1 ]]; then
      log_ok "[dry-run] Would back up & overwrite: ${rel_dest} -> ${BACKUP_NAME}/${rel_dest}"
      BACKED_UP_COUNT=$((BACKED_UP_COUNT + 1))
      INSTALLED_COUNT=$((INSTALLED_COUNT + 1))
      return 0
    fi

    backup_existing_file "${rel_dest}"
    BACKED_UP_COUNT=$((BACKED_UP_COUNT + 1))
    cp "${src}" "${dest}"
    record_manifest_entry "${src_sha}" "${mod}" "${rel_dest}"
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
  record_manifest_entry "${src_sha}" "${mod}" "${rel_dest}"
  log_ok "Installed: ${rel_dest}"
  INSTALLED_COUNT=$((INSTALLED_COUNT + 1))
}

# Handle --uninstall (manifest-tracked, allowlist-validated, LF-normalized SHA-256, module-scoped)
if [[ $DO_UNINSTALL -eq 1 ]]; then
  if [[ $DRY_RUN -eq 1 ]]; then
    log_info "Uninstalling CCFK files from ${TARGET_DIR} (dry-run)..."
  else
    log_info "Uninstalling CCFK files from ${TARGET_DIR}..."
  fi

  if [[ ! -f "${MANIFEST_PATH}" ]]; then
    log_warn "No CCFK manifest found at ${MANIFEST_REL}. Refusing to delete untracked files."
    exit 0
  fi

  remaining_manifest="$(mktemp)"
  missing_count=0

  while IFS=$'\t' read -r recorded_sha mod rel_path; do
    recorded_sha="${recorded_sha%$'\r'}"
    mod="${mod%$'\r'}"
    rel_path="${rel_path%$'\r'}"
    [[ -z "${rel_path}" ]] && continue


    if ! is_allowed_ccfk_path "${mod}" "${rel_path}"; then
      log_warn "Refusing disallowed manifest path (not a known CCFK file): ${rel_path}"
      REJECTED_COUNT=$((REJECTED_COUNT + 1))
      continue
    fi

    if ! module_selected "${mod}"; then
      printf "%s\t%s\t%s\n" "${recorded_sha}" "${mod}" "${rel_path}" >> "${remaining_manifest}"
      continue
    fi

    full_path="${TARGET_DIR}/${rel_path}"
    if [[ ! -f "${full_path}" ]]; then
      missing_count=$((missing_count + 1))
      continue
    fi

    current_sha="$(file_sha256 "${full_path}")"
    if [[ "${current_sha}" != "${recorded_sha}" ]]; then
      if [[ $FORCE -eq 0 ]]; then
        log_skip "Modified by user (skipped; pass --force to back up & remove): ${rel_path}"
        MODIFIED_SKIPPED_COUNT=$((MODIFIED_SKIPPED_COUNT + 1))
        printf "%s\t%s\t%s\n" "${recorded_sha}" "${mod}" "${rel_path}" >> "${remaining_manifest}"
        continue
      fi

      init_backup_root
      if [[ $DRY_RUN -eq 1 ]]; then
        log_ok "[dry-run] Would back up & remove modified file: ${rel_path} -> ${BACKUP_NAME}/${rel_path}"
      else
        backup_existing_file "${rel_path}"
        rm -f "${full_path}"
        log_ok "Removed modified file (backed up original): ${rel_path}"
      fi
      BACKED_UP_COUNT=$((BACKED_UP_COUNT + 1))
      REMOVED_COUNT=$((REMOVED_COUNT + 1))
      continue
    fi

    if [[ $DRY_RUN -eq 1 ]]; then
      log_ok "[dry-run] Would remove: ${rel_path}"
    else
      rm -f "${full_path}"
      log_ok "Removed: ${rel_path}"
    fi
    REMOVED_COUNT=$((REMOVED_COUNT + 1))
  done < "${MANIFEST_PATH}"

  if [[ $DRY_RUN -eq 0 ]]; then
    if [[ -s "${remaining_manifest}" ]]; then
      mv "${remaining_manifest}" "${MANIFEST_PATH}"
    elif [[ $REJECTED_COUNT -gt 0 && $REMOVED_COUNT -eq 0 && $missing_count -eq 0 ]]; then
      rm -f "${remaining_manifest}"
      log_warn "Manifest contained only disallowed entries; preserving ${MANIFEST_REL} for inspection."
    else
      rm -f "${remaining_manifest}" "${MANIFEST_PATH}"
    fi

    if [[ $DO_SKILLS -eq 1 ]]; then
      for skill in "${CCFK_SKILLS[@]}"; do
        prune_empty_dir ".claude/skills/${skill}"
      done
      prune_empty_dir ".claude/skills"
    fi
    if [[ $DO_DOCS -eq 1 ]]; then
      prune_empty_dir "docs"
    fi
    if [[ $DO_ROUTINES -eq 1 ]]; then
      prune_empty_dir ".claude/routines"
    fi
    prune_empty_dir ".claude"
  else
    rm -f "${remaining_manifest}"
  fi

  if [[ $DRY_RUN -eq 1 ]]; then
    log_info "Uninstall dry-run complete: ${REMOVED_COUNT} file(s) would be removed, ${MODIFIED_SKIPPED_COUNT} user-modified skipped, ${REJECTED_COUNT} disallowed path(s) refused."
  else
    log_info "Uninstall complete: ${REMOVED_COUNT} file(s) removed, ${MODIFIED_SKIPPED_COUNT} user-modified skipped, ${REJECTED_COUNT} disallowed path(s) refused. Pre-existing and unrelated files were left untouched."
  fi
  if [[ $BACKUP_USED -eq 1 ]]; then
    log_info "Backed up modified files to: ${BACKUP_NAME}/ (ensure .ccfk-backup-* is in .gitignore)"
  fi
  exit 0
fi

# Handle install
resolve_source_dir

if [[ $DRY_RUN -eq 1 ]]; then
  log_info "Installing Claude Code Field Kit into ${TARGET_DIR} (dry-run)..."
else
  log_info "Installing Claude Code Field Kit into ${TARGET_DIR}..."
fi

if [[ $DO_SKILLS -eq 1 ]]; then
  for skill in "${CCFK_SKILLS[@]}"; do
    install_file "skills" "${SRC_DIR}/skills/${skill}/SKILL.md" ".claude/skills/${skill}/SKILL.md"
  done
fi

if [[ $DO_DOCS -eq 1 ]]; then
  for doc in "${CCFK_DOCS[@]}"; do
    install_file "docs" "${SRC_DIR}/docs/${doc}" "docs/${doc}"
  done
fi

if [[ $DO_ROUTINES -eq 1 ]]; then
  for routine in "${CCFK_ROUTINES[@]}"; do
    install_file "routines" "${SRC_DIR}/routines/${routine}" ".claude/routines/${routine}"
  done
fi

printf "\n"
if [[ $DRY_RUN -eq 1 ]]; then
  log_info "Dry-run summary: ${INSTALLED_COUNT} file(s) would be installed, ${UPDATED_COUNT} updated, ${UNCHANGED_COUNT} unchanged, ${SKIPPED_COUNT} skipped, ${BACKED_UP_COUNT} backed up."
else
  log_info "Done: ${INSTALLED_COUNT} file(s) installed, ${UPDATED_COUNT} updated, ${UNCHANGED_COUNT} unchanged, ${SKIPPED_COUNT} skipped."
  if [[ $BACKUP_USED -eq 1 ]]; then
    log_info "Original overwritten files backed up to: ${BACKUP_NAME}/ (add .ccfk-backup-* to .gitignore so backups are not committed)"
  fi

  # Tailor next steps strictly to what was actually installed
  if [[ $INSTALLED_COUNT -gt 0 ]]; then
    printf "%sNext steps:%s\n" "${BOLD}" "${RESET}"
    step=1
    if [[ $DO_SKILLS -eq 1 ]]; then
      printf "  %d. Run %s/prune-context --audit-only%s to inspect bloated CLAUDE.md or MCP scaffolding before changing anything.\n" "${step}" "${CYAN}" "${RESET}"
      step=$((step + 1))
      printf "  %d. Run %s/verify-bootstrap%s so Claude proves your real app end-to-end and writes .claude/skills/verify/SKILL.md.\n" "${step}" "${CYAN}" "${RESET}"
      step=$((step + 1))
    fi
    if [[ $DO_DOCS -eq 1 ]]; then
      if [[ $DO_SKILLS -eq 1 ]]; then
        printf "  %d. Run %s/init-principles%s to replace the CCFK-TEMPLATE starters in docs/PRODUCT.md, DESIGN.md, and SECURITY.md.\n" "${step}" "${CYAN}" "${RESET}"
      else
        printf "  %d. Customize docs/PRODUCT.md, docs/DESIGN.md, and docs/SECURITY.md (remove the CCFK-TEMPLATE header once filled out).\n" "${step}"
      fi
      step=$((step + 1))
    fi
    if [[ $DO_ROUTINES -eq 1 ]]; then
      printf "  %d. Configure 1–2 weekly cloud routines at claude.ai/code/routines (or /schedule) using prompts from .claude/routines/.\n" "${step}"
    fi
  fi
fi
