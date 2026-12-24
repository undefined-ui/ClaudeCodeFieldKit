# Routine 02 — Weekly Flaky Tests Root-Cause Fix

- **Cadence**: Weekly (Tuesday morning)
- **Trigger**: Schedule (cloud scheduled task)
- **Recommended Connectors**: GitHub (Actions / CI run logs)
- **Risk Level**: Medium (Draft PR only; enforce hard branch limits with GitHub branch protection)

## Prompt (Copy & Paste)

```text
Review the past 14 days of CI runs on the default branch and PRs to find flaky tests, diagnose their true root causes (races, shared state, port/DB leaks, wall-clock/ordering bugs, or underlying production defects), and fix them cleanly.

Never "fix" flakes by adding arbitrary sleeps, blindly inflating timeouts, wrapping tests in retries, skipping/quarantining tests, or weakening assertions.

Prove each fix via deterministic failure reproduction before the fix plus clean pass after, a race detector where available, or >= 30 stress runs under realistic concurrency.

Safety & output rules:
- Work on a single claude/flaky-tests-fix branch and open at most one Draft PR. Never push to main or auto-merge.
- Run .claude/skills/verify/SKILL.md or the repository's full test suite before opening the PR (if neither exists, note that in the PR).
- If no flaky tests occurred or none can be diagnosed with high confidence, report findings without opening a speculative PR.
- Include failing CI links, root cause per test, stress-verification evidence, and full verification output in the Draft PR body.
```
