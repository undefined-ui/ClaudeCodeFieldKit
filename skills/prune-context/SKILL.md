---
name: prune-context
description: Audits CLAUDE.md, .claude/rules, and MCP configs to strip bloated scaffolding and outdated workarounds while keeping rules backed by real recurring mistakes. Backs up originals before editing.
argument-hint: "[--audit-only]"
disable-model-invocation: true
---

# Prune Context — Strip Scaffolding, Keep Only What Earns Its Keep

Modern models perform better when you give them clear outcomes, a strong verification loop (`.claude/skills/verify/SKILL.md`), and durable product/design/security principles — instead of hundreds of lines of micromanagement and noisy MCP schemas.

*(Tip: Claude Code also includes `/doctor prompt-audit` for built-in prompt diagnostics. Use `/prune-context` when you want a structured DELETE / MOVE / KEEP / DISABLE plan and backed-up edits across your repo's context files.)*

Arguments passed: `$ARGUMENTS`

## Step 1 — Inventory All Context & Scaffolding

Locate and read every instruction and tool configuration file in this repository (inspect user-level configs read-only if relevant):
- `CLAUDE.md`, `CLAUDE.local.md`, and nested `**/CLAUDE.md` files
- `.claude/rules/**`
- Other agent instruction files if present (`AGENTS.md`, `.cursor/rules/**`, `.cursorrules`, `.github/copilot-instructions.md`) — treat `AGENTS.md` and cross-tool files neutrally, noting only duplication or conflicts with `CLAUDE.md`
- Project MCP configuration files (`.mcp.json`, `.claude/settings.json`, `.claude/settings.local.json`)
- Note for **cloud Projects / web sessions**: `.mcp.json` is not loaded in cloud threads; connectors are configured in `claude.ai` settings. Mention this if auditing a cloud-first repo.
- Installed skills under `.claude/skills/`

Measure total line count and approximate token footprint of always-loaded context.

## Step 2 — Classify Every Section & MCP Server

Sort each rule block, instruction section, and MCP server into one of **four buckets**:

1. **DELETE (Scaffolding & Micromanagement)**
   - Generic coding advice the model already knows ("write clean code", "follow SOLID", "handle errors properly").
   - Step-by-step workflow micromanagement duplicating built-in Claude Code behavior ("first read files, then plan, then edit, then test").
   - Stale workarounds for older model quirks or deleted directories/scripts.
   - Duplicated rules repeated across multiple files.
   - Heavy code-graph / AST-indexing MCPs that duplicate native `Grep`, `Glob`, and `Read` without measurable value.

2. **MOVE TO `docs/` OR `verify` (Durable Principles, Not Prompt Bloat)**
   - Product goals, tradeoffs, and non-goals -> `docs/PRODUCT.md`
   - Architecture, UI/UX, and API design principles -> `docs/DESIGN.md`
   - Threat model, accepted risks, and auth invariants -> `docs/SECURITY.md`
   - End-to-end test procedures -> `.claude/skills/verify/SKILL.md` (via `/verify-bootstrap`)

3. **KEEP (High-Signal, Earned Rules)**
   - Non-obvious repo commands (exact build, migration, codegen, or test invocation).
   - Hard invariants where the latest model has repeatedly made mistakes in this codebase.
   - Short pointers to `docs/PRODUCT.md`, `docs/DESIGN.md`, and `docs/SECURITY.md`.
   - Critical environment quirks that cannot be inferred from reading the repo.

4. **DISABLE / REVIEW (MCP Servers & Connectors)**
   - Flag MCP servers that inject large tool schemas on every turn without regular use.
   - Keep high-signal external connectors that provide genuinely unavailable context or actions (e.g., GitHub, Slack, Datadog, Sentry, Linear) when actively used.

## Step 3 — Present the Audit Table Before Touching Anything

Show a concise table with:
- Current always-loaded footprint (files, total lines, MCP server count)
- Proposed footprint after pruning (target: lean `CLAUDE.md` under ~60–100 lines, or minimal pointers to `docs/`)
- Item-by-item breakdown: `File / Section / MCP` | `Action (DELETE / MOVE / KEEP / DISABLE)` | `Reason`

If `$ARGUMENTS` contains `--audit-only`, **stop here** and do not modify any files.

## Step 4 — Back Up & Apply (Only After User Confirmation)

Ask the user to confirm which actions to apply. Once confirmed:
1. Create a timestamped backup directory `.ccfk-backup-<YYYYMMDD-HHMMSS>-<pid>/` (remind the user to keep `.ccfk-backup-*` in `.gitignore`) and copy every file you plan to edit or delete into it first.
2. Move durable principles into `docs/PRODUCT.md`, `docs/DESIGN.md`, or `docs/SECURITY.md` (replacing starter `CCFK-TEMPLATE` placeholders if present, or merging with real existing content).
3. Rewrite `CLAUDE.md` to be ruthlessly concise — or remove it if zero repo-specific rules remain.
4. For MCP changes, edit only project-scoped `.mcp.json` / `.claude/settings.json` as approved; never silently modify user-global configs without explicit approval.

## Step 5 — Report & Re-Introduction Rule

Summarize before/after line counts, backup location, and leave the user with the re-introduction rule:
> Run your next 3–5 real tasks with the pruned setup. Only re-introduce a rule into `CLAUDE.md` if you observe the latest model making the **exact same mistake twice**.
