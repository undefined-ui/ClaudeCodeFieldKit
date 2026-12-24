---
name: prune-context
description: Audits CLAUDE.md, .claude/rules, and MCP configurations to strip bloated scaffolding, outdated model workarounds, and noisy MCPs, keeping only rules backed by real recurring mistakes. Always backs up files before editing.
when_to_use: Use when CLAUDE.md has grown bloated, when upgrading to a newer Claude model, when sessions feel slow or over-constrained, or when asked to clean up Claude Code context and MCP scaffolding.
argument-hint: "[--audit-only]"
disable-model-invocation: true
---

# Prune Context — Strip Scaffolding, Keep Only What Earns Its Keep

Modern models perform better when you give them clear outcomes, a strong verification loop, and durable product/design/security principles — instead of thousands of lines of micromanagement and redundant MCPs.

Arguments passed: `$ARGUMENTS`

## Step 1 — Inventory All Context & Scaffolding
Locate and read every instruction and tool configuration file in this repository (and inspect, without modifying, user-level configs if relevant):
- `CLAUDE.md`, `CLAUDE.local.md`, and any nested `**/CLAUDE.md` files
- `.claude/rules/**`
- Legacy agent rule files (`.cursorrules`, `.cursor/rules/**`, `AGENTS.md`, `.github/copilot-instructions.md`) if referenced
- MCP configuration files (`.mcp.json`, `.claude/settings.json`, `.claude/settings.local.json`)
- Installed skills under `.claude/skills/`

Measure the total line count and approximate token footprint of always-loaded context.

## Step 2 — Classify Every Section & MCP Server

Evaluate each rule block, instruction section, and MCP server into one of **four buckets**:

1. **DELETE (Scaffolding & Micromanagement)**
   - Generic coding advice the model already knows ("write clean code", "follow SOLID", "handle errors properly", "use descriptive variable names").
   - Step-by-step workflow micromanagement that duplicates built-in Claude Code behavior ("first read files, then plan, then edit, then test").
   - Stale workarounds for older model quirks or long-deleted directories/scripts.
   - Duplicated rules repeated across multiple files.
   - Code-graph / AST-indexing MCPs or heavy search MCPs that duplicate native `Grep`, `Glob`, and `Read` without measurable value.

2. **MOVE TO `docs/` (Durable Principles, Not Prompt Bloat)**
   - Product goals, user tradeoffs, and non-goals -> `docs/PRODUCT.md`
   - Architecture, UI/UX, and API design principles -> `docs/DESIGN.md`
   - Threat models, trust boundaries, auth invariants -> `docs/SECURITY.md`
   - End-to-end test procedures -> `.claude/skills/verify-project/SKILL.md` (via `/verify bootstrap`)

3. **KEEP (High-Signal, Earned Rules)**
   - Non-obvious repo commands (exact build, migration, codegen, or test invocation).
   - Hard invariants where the model has repeatedly made mistakes in this codebase (e.g. a subtle ORM pitfall, a non-standard deployment constraint, a forbidden directory).
   - Critical environment quirks that cannot be inferred from reading the repo.

4. **DISABLE / REVIEW (MCP Servers)**
   - Flag MCP servers that add large tool schemas to every turn without regular use.
   - Keep external-system MCPs that provide genuinely unavailable context or actions (e.g. GitHub, Slack, Datadog, Sentry, Linear, Postgres read-only) when actively used.

## Step 3 — Present the Audit Table Before Touching Anything

Show a concise table with:
- Current always-loaded footprint (files, total lines, MCP server count)
- Proposed footprint after pruning (target: lean `CLAUDE.md` under ~60–100 lines, or removed entirely if nothing earns its keep)
- Item-by-item breakdown: `File / Section / MCP` | `Action (DELETE / MOVE / KEEP / DISABLE)` | `Reason`

If `$ARGUMENTS` contains `--audit-only`, **stop here** and do not modify any files.

## Step 4 — Back Up & Apply (Only After User Confirmation)

Ask the user to confirm which actions to apply (all recommended, or specific items). Once confirmed:
1. Create a timestamped backup directory `.ccfk-backup-<YYYYMMDD-HHMMSS>/` (verify it is ignored by `.gitignore`, or warn the user not to commit it) and copy every file you plan to edit or delete into it first.
2. Move durable principles into `docs/PRODUCT.md`, `docs/DESIGN.md`, or `docs/SECURITY.md` (preserving existing content if those files already exist).
3. Rewrite `CLAUDE.md` to be ruthlessly concise — or delete it if zero repo-specific rules remain.
4. For MCP changes, edit only project-scoped `.mcp.json` / `.claude/settings.json` as approved; never silently delete user-global configs without explicit approval.

## Step 5 — Report & Re-Introduction Rule

Summarize before/after line counts, backup location, and leave the user with the golden rule:
> Run your next 3–5 real tasks with the pruned setup. Only re-introduce a rule into `CLAUDE.md` if you observe the latest model making the **exact same mistake twice**.
