# Routine 06 — Weekly Performance & CI Target Tuning

- **Cadence**: Weekly (Saturday or Sunday)
- **Trigger**: Schedule (cloud scheduled task)
- **Recommended Connectors**: GitHub (Actions / CI timings; optional: Datadog / APM)
- **Risk Level**: Medium (Draft PR only; enforce hard branch limits with GitHub branch protection)

## Configure Before Enabling
Replace `[REPLACE ME ...]` inside the prompt below with your real numeric goal (e.g., `Keep GitHub Actions CI p90 wall-clock duration < 5 minutes` or `Keep main production bundle gzip < 150 KB`).

## Prompt (Copy & Paste)

```text
Weekly target-driven optimization routine.

Target Metric & Goal:
[REPLACE ME — e.g., "Keep GitHub Actions CI p90 wall-clock duration < 5 minutes" or "Keep main production bundle gzip < 150 KB"]

First check: If the "[REPLACE ME ...]" target above has not been customized, stop immediately and report that a real numeric target must be configured before running.

Otherwise:
1. Establish an honest baseline: use median of >= 5 runs for local benchmarks (never claim p90 from 3 runs), or real median and p90 from >= 20–50 recent CI/telemetry runs.
2. Profile the top structural bottleneck and implement clean, verifiable improvements one at a time. Never game the metric by deleting tests, disabling lint/typecheck, weakening assertions, or violating docs/SECURITY.md (skip docs/SECURITY.md if it still contains the CCFK-TEMPLATE marker).
3. Gate every change with .claude/skills/verify/SKILL.md or the repository's full test suite (if neither exists, note that in the PR), then re-measure identically and revert any change that regresses correctness or yields <5% improvement when already under target.

Safety & output rules:
- Work on a dated branch claude/weekly-perf-tuning-<YYYY-MM-DD> and open at most one Draft PR. If an open Draft PR from a prior run of this routine already exists, update that branch/PR instead of opening a second one. Never push to main or auto-merge.
- If already comfortably meeting target with no clean >= 5% win available, exit cleanly without opening a PR.
- Include exact baseline vs. after measurements (command, sample size, median/p90, delta) and verification evidence in the Draft PR body.
```
