# Routine 01 — Weekly Dead Code & Unused Dependency Cleanup

- **Cadence**: Weekly (Monday morning)
- **Trigger**: Schedule (cloud scheduled task)
- **Recommended Connectors**: GitHub
- **Risk Level**: Low (Draft PR only; enforce hard branch limits with GitHub branch protection)

## Prompt (Copy & Paste)

```text
Find and remove provably unused internal code, orphaned files, unreachable branches, and unused dependencies in this repository.

Use existing static analyzers if configured plus full-repo reference checks. Skip anything that may be invoked dynamically (file-based routes, reflection, public exports, CLI/webhook entry points, migrations) unless unreachability is proven.

Safety & output rules:
- Work on a single claude/dead-code-cleanup branch and open at most one Draft PR (<= 15 files or <= 400 lines removed per run so review stays fast). Never push to main or auto-merge.
- Run .claude/skills/verify/SKILL.md or the repository's build and test suite before opening the PR (if neither exists, note that clearly in the PR and keep changes minimal). Never weaken tests to make removals pass.
- If no high-confidence dead code is found, exit cleanly without opening a PR.
- In the Draft PR body, summarize each removal, how unreachability was proven, and exact verification results.
```
