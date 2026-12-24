# Weekly Cloud Routines (Claude Code Scheduled Tasks)

These 6 routine prompts are designed for **Claude Code Scheduled Tasks** (formerly **Routines**), which run autonomously on Anthropic-managed cloud infrastructure (or your self-hosted environment) on a recurring schedule, API call, or GitHub event — even when your laptop is closed.

> **Official terminology note (Dec 2026):** In Claude Code docs, cloud routines are now called **Scheduled Tasks** (the earlier name *Routines* still appears in the UI and URL). Create and manage them at `claude.ai/code/routines` or from the CLI via `/schedule`.

---

## Recommended Weekly Cadence

Stagger routines across the week so PRs arrive in small, reviewable batches instead of flooding Monday morning:

| Day | Routine | File | Risk | Primary Connectors |
| --- | --- | --- | --- | --- |
| **Monday** | Dead Code & Unused Dependency Cleanup | [`01-dead-code-cleanup.md`](./01-dead-code-cleanup.md) | Low | GitHub |
| **Tuesday** | Flaky Tests Root-Cause Fix | [`02-flaky-tests-root-cause.md`](./02-flaky-tests-root-cause.md) | Medium | GitHub (Actions/CI) |
| **Wednesday** | Inline Shipped Feature Flags & Experiments | [`03-inline-shipped-flags.md`](./03-inline-shipped-flags.md) | Medium | GitHub, Flag Provider (optional) |
| **Thursday** | Fuzzing & Edge-Case Crash Hunt | [`04-fuzz-and-crash-hunt.md`](./04-fuzz-and-crash-hunt.md) | Low–Med | GitHub, Sentry/Datadog (optional) |
| **Friday** | Docs & Skill Drift Sync | [`05-docs-drift-sync.md`](./05-docs-drift-sync.md) | Low | GitHub |
| **Weekend** | Weekly Performance & CI Target Tuning | [`06-weekly-perf-target.md`](./06-weekly-perf-target.md) | Medium | GitHub (Actions/CI), APM (optional) |

---

## How to Set Up a Routine in 60 Seconds

1. **Install CCFK skills and docs in your repo first** (especially `.claude/skills/verify-project/SKILL.md` via `/verify bootstrap` and `docs/PRODUCT.md`, `DESIGN.md`, `SECURITY.md`), because every routine relies on your verification gate.
2. Open **`claude.ai/code/routines`** (or run **`/schedule`** in Claude Code CLI).
3. Click **New routine / scheduled task**:
   - Select your target repository (and base branch, usually `main`).
   - Attach the required connectors (at minimum **GitHub**; add CI/telemetry/flag connectors if you use them).
   - Set the **Schedule** trigger (e.g., weekly on the recommended day).
   - Paste the **Prompt** section from the chosen routine file, replacing any bracketed project config values (like your target metric in Routine #6).
4. Run it once manually to verify that it opens a clean **Draft PR** and passes your verification gate.

---

## Universal Safety Rules Built Into Every Routine

Every routine in this kit enforces the same non-negotiable guardrails:
- **Draft PRs only**: Never push directly to `main` and never auto-merge.
- **Bounded blast radius**: Cap diff size per run so every PR takes <5 minutes for a human to review.
- **Verification required**: Every PR must pass the repo's verification gate (`.claude/skills/verify-project/SKILL.md` + test suite) with observed evidence in the PR body.
- **Zero silent hacks**: Never suppress linter warnings, skip tests, weaken assertions, or delete code with uncertain dynamic references.
- **Skip cleanly when nothing qualifies**: If there is no high-confidence win this week, exit cleanly without opening a noisy PR.
