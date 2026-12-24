# Routine 03 — Weekly Inline Shipped Feature Flags & Experiments

- **Cadence**: Weekly (Wednesday morning)
- **Trigger**: Schedule (cloud scheduled task)
- **Recommended Connectors**: GitHub (optional: LaunchDarkly / Statsig / PostHog / Flagsmith)
- **Risk Level**: Medium (Draft PR only; enforce hard branch limits with GitHub branch protection)

## Prompt (Copy & Paste)

```text
Find feature flags and A/B experiments that have been 100% rolled out or permanently retired for >= 30 days (verified via connected flag provider or git history), inline the winning code path, and remove the dead branch, flag scaffolding, and obsolete tests.

Never remove operational kill-switches, circuit breakers, billing/plan entitlement gates, active experiments, or any flag whose rollout status is uncertain.

Safety & output rules:
- Work on a dated branch claude/inline-shipped-flags-<YYYY-MM-DD> and open at most one Draft PR (keep it reviewable; prioritize the highest-confidence flags). If an open Draft PR from a prior run of this routine already exists, update that branch/PR instead of opening a second one. Never push to main or auto-merge.
- Run .claude/skills/verify/SKILL.md or the repository's test suite before opening the PR (if neither exists, note that in the PR and keep changes minimal).
- If no flags meet the >= 30-day high-confidence bar, exit cleanly without opening a PR and list any stale flags (>90 days old) for human review.
- Document each removed flag, winning path kept, proof (>= 30 days status/commit), and verification output in the Draft PR body.
```
