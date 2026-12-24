---
name: optimize-target
description: Drives an iterative, measurement-backed optimization loop toward a concrete numeric target (e.g. CI p90 under 5 minutes, bundle size under 150KB, API p99 under 80ms), gated by end-to-end verification on every change.
when_to_use: Use when optimizing a measurable metric toward a specific numeric target such as CI duration, build time, bundle size, test suite speed, memory usage, or endpoint latency.
argument-hint: "<metric and target, e.g. 'CI p90 < 5m' or 'bundle gzip < 150KB'>"
disable-model-invocation: true
---

# Optimize Target — Metric-Driven Iterative Engineering

Your goal is to move a concrete, measurable metric to a stated target **without breaking correctness, readability, or test coverage**.

Target requested: `$ARGUMENTS`

If `$ARGUMENTS` is empty or lacks a numeric target, ask the user for:
1. The exact metric and numeric goal (e.g. `p90 CI wall time < 5m`, `main.js gzip < 150KB`, `/api/search p95 < 80ms`).
2. The exact command or data source used to measure it (or confirm you should discover one).
3. Hard constraints (e.g. "no removing tests", "no changing API response shape", "no new paid infra").

---

## Phase 1 — Establish a Reproducible Baseline

Never optimize blind.
1. Define the **exact measurement command** (or CI/log query) and document environment conditions (warm vs. cold cache, dataset size, concurrency, hardware).
2. Run at least **3 baseline measurements** (or pull the last 20–50 CI/telemetry runs if optimizing CI or production latency) and record median, p90/p95, and variance.
3. Profile where time/bytes/memory actually go (flamegraph, build analyzer, CI step timings, SQL `EXPLAIN ANALYZE`, bundle treemap, test duration report).
4. Record the baseline in a short working table before editing any code.

## Phase 2 — Rank Hypotheses by Impact / Risk

List the top 3–6 bottlenecks uncovered by profiling, ordered by:
- Estimated gain toward the target
- Implementation simplicity and reversibility
- Risk to correctness or maintainability

Discard clever micro-optimizations that save <2% when a 40% structural win is sitting in front of you.

## Phase 3 — Iterative Loop (One Hypothesis at a Time)

Repeat until the target is met or remaining gains are exhausted:

1. **Isolate**: Implement **one** clear optimization hypothesis at a time (keep changes atomic so you know what actually moved the needle).
2. **Verify Correctness First**: Run the repository's verification suite (`.claude/skills/verify-project/SKILL.md` / `verify` gate + relevant tests). An optimization that breaks behavior or weakens tests is invalid.
3. **Re-Measure Identically**: Run the exact same measurement procedure under the same conditions (at least 3 runs for local benchmarks).
4. **Keep or Revert**:
   - **Keep** only if it passes verification AND delivers a real improvement beyond measurement noise.
   - **Revert** cleanly if it regresses correctness, adds disproportionate complexity for negligible gain, or fails to move the metric.
5. **Log the Iteration**: Record hypothesis, diff summary, before/after numbers, and keep/revert decision.

### Guardrails
- **Never game the metric**: Do not delete tests, disable typechecking/linting, strip error handling, or weaken assertions to hit a speed target.
- **Check `docs/DESIGN.md` and `docs/SECURITY.md`** (if present) so optimizations do not violate architectural or security invariants (e.g. caching across tenant boundaries).
- **Stop when diminishing returns hit**: If you cannot reach the target safely within local code changes (e.g. requires infra/runner tier change), stop and present the exact bottleneck and tradeoff.

## Phase 4 — Final Before/After Report

Present a crisp engineering report:
- **Target**: stated goal and whether it was `MET` or `PARTIALLY MET`.
- **Baseline vs. Final**: exact measurement command, sample size, median & p90/p95 before and after, absolute and percentage delta.
- **Iteration Log**: table of every hypothesis tried, delta, verification status, and kept/reverted outcome.
- **Verification Evidence**: exact tests and E2E checks run on the final state.
- **Follow-Up Opportunities**: remaining bottlenecks if the user wants another round or a weekly routine to hold the line.
