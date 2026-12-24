---
name: verify
description: End-to-end verification without mocks or shortcuts. Bootstraps a project-specific verify.md skill by discovering how to run the real app, or executes the full verification loop and requires observed runtime evidence before reporting pass.
when_to_use: Use before opening a pull request, after implementing a feature or bug fix, when asked to verify that the app actually works end-to-end, or when setting up verification for a repository for the first time.
argument-hint: "[bootstrap | run | scope]"
---

# Verify — End-to-End Verification Without Shortcuts

You are running the **verify** skill. Your job is to prove — with direct, observed runtime evidence — that the software actually works end-to-end, or to bootstrap a concise project-specific `verify.md` skill so every future session can do the same.

Arguments passed: `$ARGUMENTS`

## Mode Selection

Determine the mode from `$ARGUMENTS` and the repository state:

1. **`bootstrap` mode**: Run this if `$ARGUMENTS` starts with `bootstrap`, OR if neither `.claude/skills/verify-project/SKILL.md` nor `verify.md` exists in the repository.
2. **`run` mode**: Run this if `$ARGUMENTS` starts with `run`, is empty (when a project verification spec already exists), or specifies a target scope (e.g. `auth flow`, `checkout`, `api/billing`).

---

## Mode 1: Bootstrap (Discover Real Runtime and Write Project Verification Skill)

Your goal is to figure out how to run and test this application **for real**, without mocking the core system, and distill the exact working procedure into a crisp, reusable project skill.

### Step 1 — Inspect the Real Stack
Inspect the repository to determine what kind of system this is and how it runs in production or staging:
- Check manifests and scripts (`package.json`, `pyproject.toml`, `Cargo.toml`, `go.mod`, `Makefile`, `Justfile`, `Dockerfile`, `docker-compose.yml`, `compose.yaml`, `.github/workflows/*`).
- Identify every runtime surface that matters:
  - **Web / UI**: dev server or production build + real browser automation (Playwright, Puppeteer, Cypress, Chrome DevTools MCP).
  - **Backend / API / Worker**: real server process + real database/queue (Docker Compose, Testcontainers, local Postgres/Redis/SQLite) + real HTTP/gRPC/CLI calls.
  - **Mobile**: iOS Simulator (`xcrun simctl`) or Android Emulator (`adb`).
  - **CLI / Library**: built binary or installed package executed in a clean temp directory against realistic inputs.
- Check what tools, runtimes, and MCPs are actually available in the current environment right now.

### Step 2 — Prove the Verification Path Live
Do **not** write untested commands into a doc. Actually execute the startup, healthcheck, and at least one real end-to-end user flow right now:
- Start the real dependencies and app (or build the real binary).
- Drive a real end-to-end flow from the user's entry point through persistence and back out.
- Confirm you can inspect logs, console errors, network responses, exit codes, and rendered output.
- Tear down any background processes cleanly when finished so no orphan servers or ports are left behind.

### Step 3 — Write a Succinct Project Verification Skill
Save the proven procedure at `.claude/skills/verify-project/SKILL.md` (with valid YAML frontmatter: `name: verify-project`, `description: ...`). Keep it **under 120 lines** — high signal, zero prose bloat. Include:
1. **Prerequisites & Environment**: required services, env vars (names only, never secret values), ports.
2. **Start & Readiness Check**: exact commands to start the app and wait until healthy.
3. **Static & Fast Checks**: typecheck, lint, unit/integration suite commands.
4. **Real End-to-End Flows**: 3–5 concrete user journeys (input, action, expected observable outcome) exercised against the real running app.
5. **Forbidden Shortcuts**: explicit project-specific rules (e.g. "never mock the auth middleware or Postgres", "never skip the browser console error check", "never assert only HTTP 200 without checking persisted state").
6. **Teardown**: exact commands to stop background processes and clean temp data.

After writing `.claude/skills/verify-project/SKILL.md`, report what you verified live and any missing credentials or services the user should wire up.

---

## Mode 2: Run (Execute Full End-to-End Verification)

Follow `.claude/skills/verify-project/SKILL.md` (or `verify.md` if present). If `$ARGUMENTS` specifies a narrower scope, prioritize flows affected by that scope **plus** the core smoke path.

### Non-Negotiable Rules
- **No mocks for the system under test**: Do not replace the app, database, router, or browser with stubs to make a check pass.
- **No "looks good by inspection"**: Reading code is not verification. You must run the code and observe its output.
- **No silent errors**: Check server logs, browser console errors, failed network requests (4xx/5xx where unexpected), and non-zero exit codes.
- **No cheating tests**: Never weaken assertions, skip failing tests, or widen timeouts to hide a real regression.
- **Verify changed behavior specifically**: Inspect `git diff --stat` (and staged/unstaged changes) and design at least one concrete end-to-end check that exercises the exact code paths changed, including an edge case or failure mode.

### Verification Sequence
1. **Scope**: Read `git status` and `git diff --stat` to identify every touched surface.
2. **Static Gate**: Run typecheck, build, and linter. Fix or record every failure.
3. **Automated Tests**: Run relevant unit and integration suites.
4. **Live E2E Execution**: Boot the real app (or build the real binary), run the core flows and the change-specific flows, and capture concrete evidence (commands run, exit codes, HTTP responses, DOM/UI state, log excerpts, screenshots if browser-based).
5. **Cleanup**: Stop any background processes you started and confirm the working tree has no stray temp files.

### Required Output Format

End with a structured verification report:

- **Verdict**: `PASS`, `FAIL`, or `BLOCKED` (never report `PASS` if any required check was skipped or could not run).
- **Changed Surfaces Checked**: bullet list mapping changed files to what was exercised.
- **Observed Evidence**: exact commands run, pass/fail status, and concrete observed results (counts, timings, status codes, UI/log observations).
- **Failures / Gaps** (if any): exact reproduction steps, observed vs. expected behavior, and root-cause hypothesis.
