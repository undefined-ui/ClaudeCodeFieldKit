# Changelog

All notable changes to **Claude Code Field Kit (CCFK)** are documented in this file.

This project adheres to [Semantic Versioning](https://semver.org/). Note that Claude Code plugin installs cache by `version` in `.claude-plugin/plugin.json` — every release that changes plugin skills bumps `version` here and in `plugin.json` along with a matching git tag (`vX.Y.Z`).

## [1.0.1] - 2026-12-24

### Fixed & Improved
- `install.sh`: cleanly upgrades unmodified CCFK files from older releases without requiring `--force` (verifying current SHA-256 against `.claude/.ccfk-manifest.tsv`), while still preserving user-edited and pre-existing files.
- `install.sh --uninstall`: removes `.claude/.ccfk-manifest.tsv` cleanly when all tracked files were already deleted manually on disk, while preserving the manifest if any entry remains or was refused.
- `tests/test_install.sh`: removed `python3` dependency from CRLF test (Group 9) using portable `awk`, and added Group 11 covering clean upgrades without `--force` and stale-manifest cleanup.
- `routines/04-fuzz-and-crash-hunt.md`: clarified wording to explicitly say *"skip docs/SECURITY.md if it still contains the CCFK-TEMPLATE marker"*.
- `skills/prune-context/SKILL.md`: aligned backup folder naming (`.ccfk-backup-<YYYYMMDD-HHMMSS>-<pid>/`) with `install.sh`.

## [1.0.0] - 2026-12-23

### Added
- Standard Claude Code plugin & marketplace manifests (`.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`) with plugin icon (`assets/icon.png`).
- Six Claude Code skills under `skills/`:
  - `verify-bootstrap` — complements built-in `/verify` by discovering real runtimes without mocks and writing `.claude/skills/verify/SKILL.md` (supports monorepo package paths).
  - `prune-context` — audits `CLAUDE.md`, `.claude/rules/`, and MCP configs with timestamped backups.
  - `init-principles` — generates repo-specific `docs/PRODUCT.md`, `docs/DESIGN.md`, and `docs/SECURITY.md` (including accepted risks / non-concerns).
  - `optimize-target` — measurement-backed iterative optimization gated by verification.
  - `pr-steward` — cloud-compatible PR stewarding via `gh api` REST endpoints or GitHub MCP.
  - `explain-codebase` — self-contained interactive single-file HTML architecture explorer.
- Three starter principle templates under `docs/` (`PRODUCT.md`, `DESIGN.md`, `SECURITY.md`) marked with `CCFK-TEMPLATE` sentinels.
- Six weekly cloud routine prompts under `routines/` with safety guardrails embedded inside every copy-pasteable prompt.
- Modular `install.sh` supporting local and remote `curl | bash` installs, SHA-256 manifest-tracked safe `--uninstall`, collision-free backups, and `--dry-run`.
- Automated test suite (`tests/test_install.sh`) and GitHub Actions CI (`.github/workflows/ci.yml`).
