# Changelog

All notable changes to **Claude Code Field Kit (CCFK)** are documented in this file.

This project adheres to [Semantic Versioning](https://semver.org/). Note that Claude Code plugin installs cache by `version` in `.claude-plugin/plugin.json` — every release that changes plugin skills bumps `version` here and in `plugin.json` along with a matching git tag (`vX.Y.Z`).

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
