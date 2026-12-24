# Routine 06 — Weekly Performance & CI Target Tuning

- **Cadence**: Weekly (Saturday or Sunday)
- **Trigger**: Schedule (cloud scheduled task)
- **Required Connectors**: GitHub (with Actions / CI timings; optional: Datadog / APM connector)
- **Risk Level**: Medium (Draft PR only, strictly gated by verification)

## Configure Before Enabling
Replace the placeholder target in the prompt below with your real numeric goal, for example:
- `CI workflow p90 wall-clock duration < 5 minutes`
- `Production web bundle gzipped JS < 150 KB`
- `Core test suite wall-clock runtime < 90 seconds`
- `/api/search endpoint p95 latency < 80 ms`

## Guardrails
- Follow the exact discipline of the **`optimize-target`** skill: establish baseline, profile real bottlenecks, test one hypothesis at a time, keep only measurable wins.
- **Never game the metric**: Do not delete tests, disable typechecking/linting, reduce coverage, weaken assertions, or break caching/tenant invariants in `docs/SECURITY.md`.
- Open **at most 1 Draft PR** per run on branch `perf/weekly-target-tuning-<YYYY-MM-DD>`, and **only** if you achieve a meaningful, verified improvement (e.g. >= 5% gain or closing a regression that pushed the metric over target).
- **Never push to `main`** or auto-merge.

## Prompt

```text
Run the weekly target-driven optimization routine.

Target Metric & Goal:
[REPLACE ME — e.g., "Keep GitHub Actions CI p90 wall-clock duration < 5 minutes" or "Keep main production bundle gzip < 150 KB"]

Process:
1. Measure the current baseline reproducibly:
   - For CI targets: pull the last 30 successful runs on the default branch and PRs, compute median and p90 duration, and break down time by job and step.
   - For build/bundle/test/runtime targets: run at least 3 baseline measurements with the exact reproducible command and record median and p90.
2. Check whether the metric is currently over target OR has regressed >10% compared to the prior week. Also identify the single largest structural bottleneck (caching, redundant installs, unparallelized jobs/tests, heavy imports, N+1 queries, unindexed lookups).
3. Select 1–2 high-leverage, low-risk optimizations. Implement one at a time.
4. Gate every change with the full test suite and end-to-end verification (.claude/skills/verify-project/SKILL.md if present). Never disable checks, remove tests, or weaken assertions to improve speed.
5. Re-measure identically and compare before vs. after. Revert any change that fails verification or produces negligible/noisy improvement (<5% when already under target).
6. If the metric is already comfortably meeting target and no high-leverage clean win (>= 5%) is available, exit cleanly with a brief status summary and do not open a PR.
7. Otherwise, open a Draft PR titled "perf: weekly target tuning (<YYYY-MM-DD>)" with:
   - Target metric and status (MET / PROGRESSING)
   - Exact baseline vs. after measurements (command, sample size, median, p90, delta)
   - Profiling breakdown explaining why the change helps
   - Full verification evidence confirming zero regressions
```
