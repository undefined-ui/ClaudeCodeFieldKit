# Routine 02 — Weekly Flaky Tests Root-Cause Fix

- **Cadence**: Weekly (Tuesday morning)
- **Trigger**: Schedule (cloud scheduled task)
- **Required Connectors**: GitHub (with Actions / CI run log access)
- **Risk Level**: Medium (Draft PR only, root-cause fixes only)

## Guardrails
- Open **at most 1 Draft PR** per run fixing **1–3 flaky tests** on branch `fix/weekly-flaky-tests-<YYYY-MM-DD>`.
- **Forbidden "fixes"**: Never add arbitrary `sleep()` calls, blindly inflate timeouts, wrap tests in retries, skip/quarantine tests without fixing, or weaken assertions.
- Must prove the fix by stress-running the affected test(s) repeatedly (**>= 10 consecutive passes**, or parallel stress run) and running the full verification gate.
- **Never push to `main`** or auto-merge.

## Prompt

```text
Run the weekly flaky-test root-cause hunt using recent CI history.

Goal:
Identify the most disruptive flaky tests from the past 7–14 days of CI runs on the default branch and PRs, diagnose their true root causes, and fix them cleanly.

Process:
1. Query recent GitHub Actions / CI runs from the last 14 days to find tests that failed and later passed on re-run without code changes (or intermittently failed on main). Rank by failure frequency and developer pain.
2. Pick the top 1–3 flaky tests to fix this week.
3. Inspect the failing CI logs and test + production code to pinpoint the exact root cause:
   - Race condition / missing synchronization / async settle bug
   - Shared mutable state, port collision, or leaked DB/filesystem state between tests
   - Non-deterministic ordering, wall-clock/timezone dependency, or unseeded randomness
   - Real intermittent bug in production code exposed by the test
4. Attempt to reproduce the flake locally (e.g., running the test in a tight loop, under parallel load, or with randomized order).
5. Implement the clean root-cause fix (in the test harness or production code). Never fix flakes by adding blind sleeps, skipping tests, adding retries, or weakening assertions.
6. Stress-verify every fixed test (>= 10 consecutive runs under realistic concurrency) AND run the full verification suite (.claude/skills/verify-project/SKILL.md if present).
7. If no flaky tests occurred in the last 14 days or none can be diagnosed with high confidence, report findings without opening a speculative PR.
8. Otherwise, open a Draft PR titled "fix(tests): eliminate flaky tests (<YYYY-MM-DD>)" with:
   - Links to recent failing CI runs for each test
   - Root cause explanation for each flake
   - Exact stress-test command and pass count (e.g. 20/20 passes)
   - Full verification evidence
```
