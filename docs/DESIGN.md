<!-- CCFK-TEMPLATE: Uninitialized starter template. Run /init-principles to replace with your project's real principles. -->
# Design & Architecture Principles

<!--
  PURPOSE: Document how this codebase is structured, how interfaces should
  behave, and which patterns to follow (or retire). Claude Code reads this to
  match your engineering taste without needing a bloated CLAUDE.md.
  Run /init-principles (or /ccfk:init-principles) to replace this template
  with your real directories, APIs, and UI/CLI conventions.

  WHAT BELONGS HERE: Module boundaries, API/data contracts, UI/CLI ergonomics,
  state & error handling rules, and legacy patterns NOT to copy.
  WHAT DOES NOT BELONG HERE: Formatter rules already enforced by a linter.
-->

## 1. System Architecture & Module Boundaries
<!-- Replace the illustrative example paths below with your repository's real directories and dependency rules. -->
- **Entry points** (illustrative examples: `src/app/`, `cmd/`, `pages/`): Thin adapters only — parse input, enforce auth, call domain layer, format response.
- **Domain / core logic** (illustrative examples: `src/domain/`, `internal/`): Pure business rules; never import HTTP request/response objects or UI components.
- **Data / persistence** (illustrative examples: `src/db/`, `repositories/`): Encapsulates queries, transactions, and migrations; domain code never builds raw SQL ad hoc.
- **External integrations** (illustrative example: `src/integrations/`): Wrapped behind a narrow internal interface with explicit timeouts and retries.

## 2. API & Data Contracts
- **Validation at the boundary**: Validate and coerce all external inputs (HTTP bodies, query params, webhooks, env vars) at the entry point using a single schema library.
- **Predictable error shapes**: Return structured, actionable errors (stable error code, human-readable message, request ID). Never leak stack traces or raw DB errors to clients.
- **Idempotency & pagination**: Mutating endpoints that may be retried accept idempotency keys; list endpoints are always bounded and paginated.
- **Schema migrations**: Prefer additive, backwards-compatible (expand-and-contract) migrations so deploys do not require downtime.

## 3. UI / UX or CLI Ergonomics
<!-- Tailor this section to your surface: web UI, mobile app, CLI, or SDK. -->
- **Single source of design tokens / components**: Reuse existing primitives; do not introduce one-off styles or duplicate components.
- **Predictable state**: Keep server state separate from local UI state; avoid hidden global singletons.
- **CLI / developer ergonomics** (if applicable): Support `--help`, non-zero exit codes on failure, machine-readable output (`--json`) when scripted, and safe `--dry-run` for destructive actions.

## 4. Error Handling, Logging & Observability
- **Fail loudly at boundaries, recover cleanly where safe**: Never swallow exceptions in empty `catch` blocks.
- **Structured logs**: Emit structured key-value logs with correlation/request IDs; never log secrets, tokens, or raw PII.
- **Actionable metrics**: Instrument critical paths (latency, error rate, queue depth) so regressions are visible before users report them.

## 5. Patterns To Follow vs. Legacy Patterns To Avoid
<!-- High-leverage guidance for AI agents: prevent copying old mistakes. -->
| Area | Preferred Pattern (Use This) | Legacy / Anti-Pattern (Do Not Copy) |
| --- | --- | --- |
| Data fetching | _e.g., typed query helpers with bound params_ | _e.g., inline ORM calls inside route handlers_ |
| Async jobs | _e.g., idempotent queue worker_ | _e.g., fire-and-forget promises in request lifecycle_ |
| Testing | _e.g., real DB + e2e flow via `/verify`_ | _e.g., heavy unit mocks that only test mock wiring_ |

## 6. Complexity Budget
- Prefer boring, standard, readable code over clever abstractions.
- Introduce a new third-party dependency only when it eliminates substantial complexity and is actively maintained.
- Delete unused code, dead feature flags, and obsolete adapters instead of keeping them "just in case".
