# Routine 02 — Weekly Flaky Tests Root-Cause Fix

- **Cadence**: Weekly (Tuesday morning)
- **Trigger**: Schedule (cloud scheduled task)
- **Recommended Connectors**: GitHub (Actions / CI run logs)
- **Risk Level**: Medium (Draft PR only; enforce hard branch limits with GitHub branch protection)

## Prompt (Copy & Paste)

```text
Review the past 14 days of CI runs on the default branch and PRs to find flaky tests, diagnose their true root causes (races, shared state, port/DB leaks, wall-clock/ordering bugs, or underlying production defects), and fix them cleanly.

Never "fix" flakes by adding arbitrary sleeps, blindly inflating timeouts, wrapping tests in retries, skipping/quarantining tests, or weakening assertions.

Prioritize proving each fix via deterministic failure reproduction before the fix plus a clean pass after, or a race/concurrency detector where available; treat stress runs (>= 30–50 runs under realistic concurrency) only as a supporting check, since repeated passes alone do not mathematically prove low-rate flakes are gone.

Safety & output rules:
- Work on a dated branch claude/flaky-tests-fix-<YYYY-MM-DD> and open at most one Draft PR. If an open Draft PR from a prior run of this routine already exists, update that branch/PR instead of opening a second one. Never push to main or auto-merge.
- Run .claude/skills/verify/SKILL.md or the repository's full test suite before opening the PR (if neither exists, note that in the PR).
- If no flaky tests occurred or none can be diagnosed with high confidence, report findings without opening a speculative PR.
- Include failing CI links, root cause per test, stress-verification evidence, and full verification output in the Draft PR body.
```
