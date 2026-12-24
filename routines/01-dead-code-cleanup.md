# Routine 01 — Weekly Dead Code & Unused Dependency Cleanup

- **Cadence**: Weekly (Monday morning)
- **Trigger**: Schedule (cloud scheduled task)
- **Required Connectors**: GitHub
- **Risk Level**: Low (Draft PR only, bounded diff)

## Guardrails
- Open **at most 1 Draft PR** per run on a branch named `chore/weekly-dead-code-<YYYY-MM-DD>`.
- Keep total diff focused and easy to review (**<= 15 files** or **<= 400 lines deleted** per run). If more dead code exists, prioritize the highest-confidence, highest-value removals and note the rest in the PR description.
- **Never delete** code that may be invoked dynamically (reflection, framework file-based routing, public SDK exports, CLI entry points, webhook handlers, migration scripts, or config-referenced plugins) unless you prove it is unreachable.
- **Never push to `main`** or auto-merge.
- Must pass full build, typecheck, test suite, and `.claude/skills/verify-project/SKILL.md` (if present).

## Prompt

```text
Run the weekly dead-code and unused-dependency cleanup for this repository.

Goal:
Find and remove provably unused internal code, orphaned files, unreachable branches, and unused dependencies — keeping the codebase lean without risking runtime regressions.

Process:
1. Inspect the repository's language/tooling and run static dead-code or unused-export analyzers if already configured (e.g., knip, ts-prune, ruff/vulture, cargo clippy, go vet, unused dependency checks) plus targeted ripgrep reference checks across the entire repo (including configs, scripts, CI workflows, and docs).
2. Double-check every candidate against dynamic usage patterns (file-based routes, framework magic, public package exports, reflection, string-based registries). Discard any candidate where reachability is ambiguous.
3. Select the highest-confidence batch (capped at <= 15 files / <= 400 lines removed so review stays fast).
4. Remove the dead code cleanly, removing now-empty helper files and unused imports/dependencies.
5. Run the full static check, test suite, and end-to-end verification (.claude/skills/verify-project/SKILL.md if present). Do not weaken or delete legitimate tests to make removals pass.
6. If nothing meets the high-confidence bar this week, stop cleanly and report "No high-confidence dead code found." Do not open an empty or low-value PR.
7. Otherwise, open a Draft PR titled "chore: weekly dead code cleanup (<YYYY-MM-DD>)" with:
   - Summary of each removed item and how unreachability was proven
   - Lines/files/dependencies removed
   - Exact verification commands run and observed pass results
```
