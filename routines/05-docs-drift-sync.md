# Routine 05 — Weekly Docs & Skill Drift Sync

- **Cadence**: Weekly (Friday morning)
- **Trigger**: Schedule (cloud scheduled task)
- **Recommended Connectors**: GitHub
- **Risk Level**: Low (Documentation & skill files only; Draft PR only)

## Prompt (Copy & Paste)

```text
Compare commits merged in the last 14 days against README.md, docs/, .claude/skills/, and CLAUDE.md (if present), and fix concrete factual drift: broken paths, stale CLI commands or flags, outdated env var names, broken relative links, or verification steps in .claude/skills/verify/SKILL.md that no longer match the codebase.

Verify every claim directly against current source code. Do not edit production application code, do not rewrite prose stylistically, do not bloat CLAUDE.md, and do not silently change product/security policy decisions (flag policy questions in the PR body instead).

Safety & output rules:
- Work on a dated branch claude/docs-drift-sync-<YYYY-MM-DD> and open at most one Draft PR (docs and skill files only, <= 15 files). If an open Draft PR from a prior run of this routine already exists, update that branch/PR instead of opening a second one. Never push to main or auto-merge.
- Validate all relative Markdown links and YAML frontmatter of any touched SKILL.md.
- If docs are already accurate, exit cleanly without opening a PR.
```
