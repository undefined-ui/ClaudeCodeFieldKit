# Routine 05 — Weekly Docs & Skill Drift Sync

- **Cadence**: Weekly (Friday morning)
- **Trigger**: Schedule (cloud scheduled task)
- **Required Connectors**: GitHub
- **Risk Level**: Low (Documentation & skill files only, Draft PR only)

## Guardrails
- Modify **documentation and skill files only** (`README.md`, `docs/**`, `.claude/skills/**`, `CLAUDE.md` if present) — do not modify production application code in this routine.
- Every factual claim you update (CLI flags, commands, env vars, file paths, API endpoints, scripts) **must be verified directly against the current codebase**.
- Keep `CLAUDE.md` lean — never bloat it with generic rules; put durable principles in `docs/` and test procedures in `.claude/skills/verify-project/SKILL.md`.
- Open **at most 1 Draft PR** per run on branch `docs/weekly-drift-sync-<YYYY-MM-DD>`. Skip if no real drift exists.
- **Never push to `main`** or auto-merge.

## Prompt

```text
Run the weekly documentation and verification-skill drift check.

Goal:
Keep README.md, docs/, and .claude/skills/ accurately synchronized with reality after the week's code changes — fixing stale commands, broken paths, outdated env vars, and drifted architecture notes.

Process:
1. Review all commits merged to the default branch in the last 7–14 days (git log --since="14 days ago" --stat).
2. Audit README.md, docs/ (including PRODUCT.md, DESIGN.md, SECURITY.md if present), .claude/skills/**, and CLAUDE.md against the actual current codebase:
   - Verify every documented file path and directory still exists
   - Verify every documented CLI command, npm/make/just script, and flag still matches the implementation
   - Verify every documented environment variable name matches current config loading
   - Verify internal relative links resolve to real files
   - Check if .claude/skills/verify-project/SKILL.md needs updates for new services, ports, or test commands
3. Fix only concrete, verified factual drift. Do NOT rewrite prose stylistically, do NOT alter product/security policy decisions without human input (flag potential policy drift in the PR description instead), and do NOT bloat CLAUDE.md.
4. Validate all modified Markdown links and YAML frontmatter (for any SKILL.md touched).
5. If everything is accurate and up to date, exit cleanly without opening a PR.
6. Otherwise, open a Draft PR titled "docs: weekly drift sync (<YYYY-MM-DD>)" with:
   - Itemized list of each drift fixed and the commit/source file it was verified against
   - Any policy/principle questions flagged for human review
```
