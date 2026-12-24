# Weekly Cloud Routines (Claude Code Scheduled Tasks)

These 6 routine prompts are designed for **Claude Code Scheduled Tasks** (formerly **Routines**), which run autonomously on Anthropic-managed cloud infrastructure (or your self-hosted environment) on a recurring schedule, API call, or GitHub event — even when your laptop is closed.

> **Terminology note (Dec 2026):** In Claude Code docs, cloud routines are now called **Scheduled Tasks** (the earlier name *Routines* still appears in the UI and URL). Create and manage them at `claude.ai/code/routines` or from the CLI via `/schedule`.

---

## Prompt Style Note

In his thread, Boris recommends short, exhaustive routine prompts without micromanaging steps. CCFK's prompts follow that **concise, outcome-oriented style (~165–255 words, including embedded safety rules)** while embedding minimal Draft-PR safety rails directly inside each copy-pasteable prompt so unattended cloud runs stay safe out of the box. Once you trust a routine on your repo, feel free to relax any scope caps.

> **Hard enforcement:** Prompts instruct Claude to use Draft PRs on `claude/...` branches and never push to `main` or auto-merge, **but prompt text is guidance, not a security boundary**. Enforce hard limits with **GitHub branch protection** on `main`.

---

## Recommended Weekly Cadence

Stagger routines across the week so Draft PRs arrive in small, reviewable batches:

| Day | Routine | File | Risk | Recommended Connectors |
| --- | --- | --- | --- | --- |
| **Monday** | Dead Code & Unused Dependency Cleanup | [`01-dead-code-cleanup.md`](./01-dead-code-cleanup.md) | Low | GitHub |
| **Tuesday** | Flaky Tests Root-Cause Fix | [`02-flaky-tests-root-cause.md`](./02-flaky-tests-root-cause.md) | Medium | GitHub (Actions/CI) |
| **Wednesday** | Inline Shipped Feature Flags & Experiments | [`03-inline-shipped-flags.md`](./03-inline-shipped-flags.md) | Medium | GitHub, Flag Provider (optional) |
| **Thursday** | Fuzzing & Edge-Case Crash Hunt | [`04-fuzz-and-crash-hunt.md`](./04-fuzz-and-crash-hunt.md) | Low–Med | GitHub, Sentry/Datadog (optional) |
| **Friday** | Docs & Skill Drift Sync | [`05-docs-drift-sync.md`](./05-docs-drift-sync.md) | Low | GitHub |
| **Weekend** | Weekly Performance & CI Target Tuning | [`06-weekly-perf-target.md`](./06-weekly-perf-target.md) | Medium | GitHub (Actions/CI), APM (optional) |

---

## How to Set Up a Routine

1. Set up your project's verification skill (`.claude/skills/verify/SKILL.md` via `/verify-bootstrap`) and initialize `docs/` (`/init-principles`) so routines verify against real behavior.
2. Open **`claude.ai/code/routines`** (or run **`/schedule`** in Claude Code CLI).
3. Create a new scheduled task:
   - Select your repository and base branch (usually `main`).
   - Attach the recommended connectors (at minimum **GitHub**).
   - Pick a weekly schedule trigger.
   - Copy and paste the **Prompt** code block from the routine file (replacing any `[REPLACE ME ...]` placeholder such as the target metric in Routine 06).
4. Trigger one manual test run to confirm it opens a clean Draft PR and passes verification.
