---
name: init-principles
description: Inspects the repository's architecture, stack, auth/data boundaries, and git history, asks 5 sharp project-specific questions, and generates customized docs/PRODUCT.md, docs/DESIGN.md, and docs/SECURITY.md with zero generic placeholders.
when_to_use: Use when initializing or refreshing docs/PRODUCT.md, docs/DESIGN.md, and docs/SECURITY.md for a repository so Claude Code can make aligned product, design, and security decisions automatically.
argument-hint: "[product | design | security | all]"
disable-model-invocation: true
---

# Init Principles — Codify Product, Design, and Security in the Repo

Your goal is to author (or refresh) `docs/PRODUCT.md`, `docs/DESIGN.md`, and `docs/SECURITY.md` so that every future human, Claude Code session, PR review, and cloud routine shares the exact same decision criteria.

Arguments passed: `$ARGUMENTS` (default: `all`).

## Step 1 — Deep Repository Reconnaissance (Before Asking Any Questions)

Do your homework first so you never ask a question you can answer from the codebase:
1. Read `README.md`, package/build manifests, directory structure, entry points, and existing `docs/`.
2. Inspect recent git history (`git log -n 20 --oneline`) to see what the team actively ships and cares about.
3. Map **product signals**: user-facing routes, CLI commands, API endpoints, billing/plan logic, onboarding flows.
4. Map **design signals**: framework, component library, design tokens/CSS system, state management, API conventions, error-handling patterns, module boundaries.
5. Map **security signals**: authentication/session mechanism, authorization checks, database/ORM layer, external webhooks/integrations, file uploads, secret/env handling, multi-tenancy boundaries, public vs. internal endpoints.

## Step 2 — Ask Exactly 5 Sharp, Project-Specific Questions

Present a brief 5-line summary of what you already inferred from the repo, then ask **at most 5 concise, high-leverage questions** covering only what the code cannot tell you:
1. **Product priority & non-goals**: What is the #1 user outcome this product optimizes for right now, and what is explicitly out of scope?
2. **Product tradeoff**: When speed, reliability, and flexibility conflict (name a concrete area you saw in the repo), which wins?
3. **Design taste & bar**: What architectural or UX quality bar must never be compromised, and what existing pattern in the repo should *not* be copied?
4. **Threat model — crown jewels**: What is the single worst security or data-loss incident that could happen here (e.g. cross-tenant leak, unauthorized billing action, secret exfiltration)?
5. **Compliance / deployment constraints**: Are there hard constraints (PII rules, backwards-compatibility SLAs, zero-downtime migrations, offline support)?

Wait for the user's answers before writing the documents. If the user says "just infer everything", proceed with clearly labeled assumptions and ask them to verify the `[Assumed]` lines afterward.

## Step 3 — Generate Concrete, Repository-Specific Principle Docs

Write the requested files (`docs/PRODUCT.md`, `docs/DESIGN.md`, `docs/SECURITY.md`). If a file already exists, merge and refine rather than blindly destroying valid existing rules.

### Strict Quality Bar
- **Zero template placeholders**: No `[TODO]`, no `<insert here>`, no vague boilerplate.
- **Grounded in real paths and invariants**: Reference actual modules, routes, tables, auth layers, and conventions from this repository.
- **Decision-oriented**: Every principle must help an engineer or agent resolve a real ambiguity (format: *"Prefer X over Y when Z"* or *"Never do X because Y"*).
- **Concise**: Aim for 80–150 lines per file so the entire set stays scannable and high-signal.

### Required Sections
- **`docs/PRODUCT.md`**: Core user & job-to-be-done, prioritized product principles, explicit non-goals, key tradeoffs, quality/latency bar, and how to judge whether a change improves the product.
- **`docs/DESIGN.md`**: Architecture boundaries, module & API conventions, UI/UX or CLI ergonomics principles, state & error-handling rules, naming/patterns to follow vs. legacy patterns to avoid.
- **`docs/SECURITY.md`**: Assets & crown jewels, trust boundaries (with concrete entry points), threat actors & top attack vectors, non-negotiable security invariants (authN/authZ, tenant isolation, input validation, secrets, dependencies), and required checks before shipping sensitive changes.

## Step 4 — Wire Light Discovery

Check whether `CLAUDE.md` exists. If it does and does not yet mention `docs/PRODUCT.md`, `docs/DESIGN.md`, and `docs/SECURITY.md`, offer to add a single 3-line pointer section (do not bloat `CLAUDE.md`). Report the generated files and any assumptions that need the user's sign-off.
