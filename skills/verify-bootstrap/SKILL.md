---
name: verify-bootstrap
description: Complements Claude Code's built-in /verify by discovering how to run your real app without mocks or shortcuts, proving an end-to-end flow live, and writing a concise project skill at .claude/skills/verify/SKILL.md (or a monorepo package path).
when_to_use: Use when setting up end-to-end verification for a repository or monorepo package for the first time, or when auditing and tightening an existing .claude/skills/verify/SKILL.md to eliminate mocks and shortcuts.
argument-hint: "[package-path or scope — defaults to repo root]"
---

# Verify Bootstrap — Generate a Strict No-Mocks Project `/verify` Skill

Claude Code includes a built-in `/verify` skill; writing a project recipe at `.claude/skills/verify/SKILL.md` replaces that built-in `/verify` skill with your repository's exact procedure (or `<package>/.claude/skills/verify/SKILL.md` in a monorepo). Your job is to discover how to run and test this application **for real**, prove the path live, and write (or tighten) that official project skill so every future `/verify` run has zero mocks and zero guesswork.

Target scope / package path: `$ARGUMENTS` (default: repository root).

---

## Step 1 — Resolve Target Skill Path

- If `$ARGUMENTS` points to a monorepo package directory (e.g. `apps/web`, `services/billing`), target `<package>/.claude/skills/verify/SKILL.md`.
- Otherwise, target `.claude/skills/verify/SKILL.md` at the repository root.
- If a file already exists at the target path, read it first so you can audit it for mocks, stale commands, or missing checks rather than discarding valid project knowledge.

## Step 2 — Inspect the Real Stack

Inspect the target repository or package to determine how it actually runs in production or staging:
- Check manifests, scripts, and CI workflows (`package.json`, `pyproject.toml`, `Cargo.toml`, `go.mod`, `Makefile`, `Justfile`, `Dockerfile`, `docker-compose.yml`, `compose.yaml`, `.github/workflows/*`).
- Identify every runtime surface that matters:
  - **Web / UI**: dev server or production build + real browser automation (Playwright, Puppeteer, Cypress, Chrome DevTools MCP).
  - **Backend / API / Worker**: real server process + real database/queue (Docker Compose, Testcontainers, local Postgres/Redis/SQLite) + real HTTP/gRPC/CLI calls.
  - **Mobile**: iOS Simulator (`xcrun simctl`) or Android Emulator (`adb`).
  - **CLI / Library**: built binary or installed package executed in a clean temp directory against realistic inputs.
- Check which runtimes, tools, and MCPs are actually available in the current environment.

## Step 3 — Prove the Verification Path Live

Do **not** write untested commands into a skill. Execute the startup, healthcheck, and at least one real end-to-end user flow right now:
1. Start the real dependencies and application (or build the real binary).
2. Drive a real end-to-end flow from the user's entry point through persistence and back out.
3. Confirm you can observe logs, browser console errors (if web), network responses, exit codes, and persisted state.
4. Tear down all background processes cleanly so no orphan servers, containers, or ports remain.

If a required external credential or service is unavailable in this environment, document the exact missing prerequisite honestly instead of fabricating a mocked pass.

## Step 4 — Write `.claude/skills/verify/SKILL.md`

Save the proven procedure at the target path (`.claude/skills/verify/SKILL.md` or `<package>/.claude/skills/verify/SKILL.md`) with valid YAML frontmatter (`name: verify`, `description: ...`). Keep it **under 120 lines** — crisp, executable, zero prose bloat. Include:

1. **Prerequisites & Environment**: required services, env var names (never secret values), ports.
2. **Static & Automated Gate**: exact typecheck, build, lint, and unit/integration test commands.
3. **Start & Readiness Check**: exact commands to start the real app and wait until healthy.
4. **Real End-to-End Flows**: 3–5 concrete user journeys (input, action, expected observable outcome) exercised against the live system.
5. **Non-Negotiable Verification Rules**:
   - Never mock the system under test (app, DB, router, or browser) to make a check pass.
   - Never report `PASS` by code inspection alone — require observed command outputs, status codes, UI/log checks, and zero unexpected console/server errors.
   - Never weaken assertions, skip failing tests, or inflate timeouts to hide regressions.
   - Always check `git diff --stat` and exercise the exact changed code paths plus an edge case.
6. **Teardown**: exact commands to stop background processes and remove temporary data.

## Step 5 — Report Back

Report:
- The exact path written (`.claude/skills/verify/SKILL.md` or package path).
- What you proved live (commands run and observed outputs).
- Any missing environment variables, services, or credentials the user should wire up for full coverage.
- Remind the user that future sessions can now run `/verify` directly to execute this project-specific recipe.
