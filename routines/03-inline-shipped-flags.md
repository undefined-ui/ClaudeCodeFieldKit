# Routine 03 — Weekly Inline Shipped Feature Flags & Experiments

- **Cadence**: Weekly (Wednesday morning)
- **Trigger**: Schedule (cloud scheduled task)
- **Required Connectors**: GitHub (optional: LaunchDarkly / Statsig / PostHog / Flagsmith MCP if used)
- **Risk Level**: Medium (Draft PR only, max 3 flags per PR)

## Guardrails
- Open **at most 1 Draft PR** per run cleaning up **1–3 clearly shipped or retired flags** on branch `chore/inline-shipped-flags-<YYYY-MM-DD>`.
- Only inline a flag when you have **verifiable proof** it is 100% rolled out (or 0% permanently retired): either from a connected flag provider, a static config defaulted to 100%/0% for >30 days in git history, or an explicit `@deprecated` / shipped marker.
- Never remove kill-switches, ops circuit breakers, billing/plan entitlement gates, or active experiments.
- Must pass full tests and `.claude/skills/verify-project/SKILL.md` (if present).
- **Never push to `main`** or auto-merge.

## Prompt

```text
Run the weekly cleanup of shipped feature flags and completed experiments.

Goal:
Find feature flags or A/B experiments that have been 100% shipped or permanently retired, inline the winning code path, and delete the obsolete branch and flag scaffolding.

Process:
1. Locate how feature flags and experiments are defined and referenced in this repository (and query the connected flag-management MCP if available).
2. Identify candidate flags that are provably finished:
   - 100% rolled out or 0% retired in the flag provider for >= 30 days, OR
   - Hardcoded/defaulted to a single state in repo config for >= 30 days (verify with git log / blame) with no active rollout references.
3. Explicitly exclude operational kill-switches, safety circuit breakers, subscription/tier entitlements, and any flag whose rollout status is uncertain.
4. Pick the top 1–3 highest-confidence flags (keep the PR small and reviewable).
5. For each flag:
   - Inline the winning branch and delete the dead branch
   - Remove the flag definition, helper boilerplate, and obsolete tests for the dead path
   - Update remaining tests so they test the live behavior directly
6. Run the full test suite and end-to-end verification (.claude/skills/verify-project/SKILL.md if present).
7. If no flags meet the high-confidence bar, exit cleanly and list any ambiguous stale flags (>90 days old) for human review without opening a PR.
8. Otherwise, open a Draft PR titled "chore(flags): inline shipped feature flags (<YYYY-MM-DD>)" with:
   - Each flag removed, winning path kept, and exact evidence (git commit/date or flag provider status)
   - Files and lines removed
   - Verification commands and observed pass results
```
