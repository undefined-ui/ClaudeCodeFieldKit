---
name: init-principles
description: Inspects repository architecture, auth/data boundaries, and git history, asks up to 5 targeted questions, and generates customized docs/PRODUCT.md, docs/DESIGN.md, and docs/SECURITY.md with zero placeholders.
argument-hint: "[product | design | security | all]"
disable-model-invocation: true
---

# Init Principles — Codify Product, Design, and Security in the Repo

Your goal is to author (or refresh) `docs/PRODUCT.md`, `docs/DESIGN.md`, and `docs/SECURITY.md` so every human, Claude Code session, PR review, and scheduled task shares the same decision criteria.

Arguments passed: `$ARGUMENTS` (default: `all`).

## Step 1 — Deep Repository Reconnaissance (Before Asking Any Questions)

Do your homework first so you never ask a question you can answer from the codebase:
1. Read `README.md`, package/build manifests, directory structure, entry points, and existing `docs/`.
2. Inspect recent git history (`git log -n 20 --oneline`) to see what the team actively ships.
3. Map **product signals**: user-facing routes, CLI commands, API endpoints, billing/plan logic, onboarding flows.
4. Map **design signals**: framework, component library, design tokens/CSS, state management, API conventions, error handling, module boundaries.
5. Map **security signals**: authentication/session mechanism, authorization checks, database/ORM layer, external webhooks/integrations, file uploads, secret/env handling, multi-tenancy boundaries, public vs. internal endpoints.

## Step 2 — Ask Up to 5 Targeted, Project-Specific Questions

Present a brief 5-line summary of what you already inferred from the repo, then ask **up to 5 concise, high-leverage questions** covering only what the code cannot tell you (skip any question already answered clearly in the repo):
1. **Product priority & non-goals**: What is the #1 user outcome this product optimizes for right now, and what is explicitly out of scope?
2. **Product tradeoff**: When speed, reliability, and flexibility conflict (name a concrete area you saw in the repo), which wins?
3. **Design taste & bar**: What architectural or UX quality bar must never be compromised, and what existing pattern in the repo should *not* be copied?
4. **Threat model — crown jewels & accepted risks**: What is the single worst security or data-loss incident here, AND what threats/areas are *accepted risks or non-concerns* where Claude should move fast instead of over-policing?
5. **Compliance / deployment constraints**: Are there hard constraints (PII rules, backwards-compatibility SLAs, zero-downtime migrations, offline support)?

Wait for the user's answers before writing the documents. If the user says "just infer everything", proceed with clearly labeled `[Assumed]` markers and ask them to verify those lines afterward.

## Step 3 — Generate Concrete, Repository-Specific Principle Docs

Write the requested files (`docs/PRODUCT.md`, `docs/DESIGN.md`, `docs/SECURITY.md`).

### Template Replacement vs. Merge Rule
- Check whether an existing target file contains the `CCFK-TEMPLATE` sentinel comment.
- **If it contains `CCFK-TEMPLATE`**: **replace it completely** with fresh, repo-specific principles (and remove the `CCFK-TEMPLATE` marker). Never merge starter template text as if it were a real team decision.
- **If it does NOT contain `CCFK-TEMPLATE`**: preserve and refine the team's existing user-authored rules rather than discarding them.

### Strict Quality Bar
- **Zero placeholders**: No `[TODO]`, no `_e.g._`, no vague boilerplate.
- **Grounded in real paths and invariants**: Reference actual modules, routes, tables, auth layers, and conventions from this repository.
- **Decision-oriented**: Every principle must resolve real ambiguity (*"Prefer X over Y when Z"* or *"Never do X because Y"*).
- **Concise**: Aim for 80–150 lines per file so the entire set stays scannable.

### Required Sections
- **`docs/PRODUCT.md`**: Core user & job-to-be-done, prioritized product principles, explicit non-goals, key tradeoffs, quality/latency bar, definition of a good change.
- **`docs/DESIGN.md`**: Actual module boundaries (using this repo's real directories), API/data contracts, UI/UX or CLI ergonomics, error/logging rules, preferred patterns vs. legacy patterns to avoid.
- **`docs/SECURITY.md`**: Crown-jewel assets, concrete trust boundaries, threat actors & top attack vectors, non-negotiable security invariants, **Accepted Risks & Non-Concerns (Safe to Move Fast)** (so Claude avoids unnecessary paranoia), and high-risk review triggers.
  *(Note: If the repository is public on GitHub and already maintains a vulnerability disclosure policy, check whether to keep a disclosure contact at the top of `docs/SECURITY.md` or place the internal threat model at `docs/THREAT_MODEL.md`.)*

## Step 4 — Wire Light Discovery

- If `CLAUDE.md` exists and does not yet mention `docs/PRODUCT.md`, `docs/DESIGN.md`, and `docs/SECURITY.md`, offer to add a 3-line pointer section (do not bloat `CLAUDE.md`).
- If `CLAUDE.md` does **not** exist yet, offer to create a minimal 5-line `CLAUDE.md` pointing Claude sessions (including cloud threads) to those three docs.

Report the generated files and any `[Assumed]` lines that need the user's sign-off.
