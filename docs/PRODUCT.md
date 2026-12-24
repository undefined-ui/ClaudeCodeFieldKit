<!-- CCFK-TEMPLATE: Uninitialized starter template. Run /init-principles to replace with your project's real principles. -->
# Product Principles

<!--
  PURPOSE: Keep this file in your repository so every engineer, Claude Code
  session, PR review, and scheduled task makes the same product tradeoffs.
  Run /init-principles (or /ccfk:init-principles) to replace this template
  with principles grounded in your real codebase.

  WHAT BELONGS HERE: Target user, core outcome, prioritized tradeoffs,
  explicit non-goals, and concrete quality bars.
  WHAT DOES NOT BELONG HERE: Sprint tasks, marketing copy, or linter rules.
-->

## 1. Core User & Job To Be Done
- **Primary user**: _Who relies on this software every day? (e.g., backend engineers debugging CI, SMB finance teams closing monthly books)_
- **Core job**: _What concrete outcome must succeed effortlessly every time?_
- **Secondary users** (if any): _Admins, integrators, API consumers — note where the primary user wins when needs conflict._

## 2. Prioritized Product Principles
<!-- Write principles as tie-breakers: "Prefer X over Y when Z." -->
1. **Correctness over speed of delivery**: Never ship silent data corruption or a misleading success state to hit a deadline.
2. **Default to zero configuration**: Smart defaults must work out of the box; expose knobs only when a real user workflow requires them.
3. **Fast, reversible feedback loops**: Prefer clear error messages with an immediate recovery action over opaque failures.
4. **Repo-specific principle #4**: _Replace with the tradeoff your team debates most often._
5. **Repo-specific principle #5**: _Replace with your core differentiator._

## 3. Explicit Non-Goals
<!-- Listing what you will NOT build prevents scope creep in both human and AI PRs. -->
- We are **not** building: _e.g., a generic workflow engine / multi-cloud abstraction / custom auth provider._
- We do **not** support: _e.g., legacy browsers, unauthenticated write endpoints, backwards compatibility below v2._

## 4. Key Tradeoffs (When Constraints Conflict)
| Tension | Default Winner | Exception / Escalation Rule |
| --- | --- | --- |
| Simplicity vs. Power-user flexibility | Simplicity | Add advanced option only after 3+ real user requests |
| Latency vs. Freshness | _Pick one for your app_ | _Document cache TTL or consistency requirement_ |
| Backwards compatibility vs. Clean API | _Pick one for your app_ | _Require deprecation window / migration guide_ |

## 5. User-Facing Quality Bar
- **Reliability**: _e.g., Core checkout / sync path must be idempotent and survive retries._
- **Performance**: _e.g., Primary interactive actions feel instant (<200ms p95); background jobs report progress._
- **Empty, loading, and error states**: Every user-facing view handles empty data, slow network, and partial failure gracefully.

## 6. Definition of a Good Change
Before shipping a feature or fix, verify:
- [ ] It directly improves the core user's job-to-be-done without violating any non-goal.
- [ ] Edge cases (empty state, invalid input, retry/timeout) behave predictably.
- [ ] It passes end-to-end verification (`.claude/skills/verify/SKILL.md` / `/verify`).
