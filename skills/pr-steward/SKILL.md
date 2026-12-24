---
name: pr-steward
description: "Stewards a pull request to merge-ready state using cloud-safe GitHub REST API calls or GitHub MCP: diagnoses and fixes CI failures at root cause, addresses review comments, audits the diff against docs/ principles, and runs verification."
when_to_use: Use when asked to take an open pull request to merge-ready, fix red CI on a PR, resolve reviewer feedback, or run a pre-merge audit against repository principles.
argument-hint: "[pr-number | branch-name]"
---

# PR Steward — Take a Pull Request to Merge-Ready

Your job is to shepherd a pull request all the way to a clean, verified, merge-ready state — fixing root causes rather than patching symptoms.

*(Note: Claude Code also offers built-in `/code-review`, `/steward`, and `/ship` commands where enabled. `pr-steward` adds repo-principle auditing against `docs/` and works consistently in both local terminals and cloud sessions.)*

Target PR: `$ARGUMENTS` (if omitted, detect the current branch with `git branch --show-current` and find its open PR via GitHub REST API or GitHub MCP).

---

## Step 1 — Gather Complete PR State (Cloud-Safe GitHub Reads)

> **Cloud session compatibility:** Do **not** use `gh pr view`, `gh pr diff`, or `gh pr checks` in cloud sessions — those commands call GitHub's GraphQL API, which Claude Code's cloud proxy rejects with HTTP 403. Use **connected GitHub MCP tools** or **`gh api` REST endpoints** below, which work in both local and cloud environments.

Determine `{owner}/{repo}` from `git remote get-url origin` and inspect the PR via GitHub MCP or `gh api` REST calls:
1. **Find PR (if number omitted)**:
   `gh api "repos/{owner}/{repo}/pulls?state=open&head={owner}:{branch}"`
2. **PR metadata, head SHA, base branch, mergeable state**:
   `gh api "repos/{owner}/{repo}/pulls/{number}"`
3. **Changed files & diff**:
   `gh api "repos/{owner}/{repo}/pulls/{number}/files" --paginate` (and `git diff origin/{base}...HEAD` locally)
4. **CI check runs & workflow status**:
   `gh api "repos/{owner}/{repo}/commits/{head_sha}/check-runs"` and `gh api "repos/{owner}/{repo}/commits/{head_sha}/status"`
   For any failed check run, inspect its job logs via `gh api "repos/{owner}/{repo}/actions/jobs/{job_id}/logs"` (or GitHub MCP). If the log download redirect is blocked by a cloud proxy, fall back to check-run annotations and summary via `gh api "repos/{owner}/{repo}/check-runs/{check_run_id}/annotations"`.
5. **All review comments & issue comments**:
   - Inline review comments: `gh api "repos/{owner}/{repo}/pulls/{number}/comments" --paginate`
   - Reviews: `gh api "repos/{owner}/{repo}/pulls/{number}/reviews" --paginate`
   - Top-level conversation comments: `gh api "repos/{owner}/{repo}/issues/{number}/comments" --paginate`
6. **Repository principles**: Read `docs/PRODUCT.md`, `docs/DESIGN.md`, and `docs/SECURITY.md` if they exist.

## Step 2 — Audit Against Repository Principles

For each of `docs/PRODUCT.md`, `docs/DESIGN.md`, and `docs/SECURITY.md`:
- **If a file contains `CCFK-TEMPLATE`**: do **not** enforce starter placeholders as blocking rules. Skip enforcing that file and note in your report that `/init-principles` has not been run yet.
- **If initialized**: audit the PR diff against:
  - **Product (`docs/PRODUCT.md`)**: matches stated user outcome, avoids non-goals and scope creep.
  - **Design (`docs/DESIGN.md`)**: respects module boundaries, API contracts, error handling, and preferred patterns.
  - **Security (`docs/SECURITY.md`)**: upholds authN/authZ, tenant isolation, input validation, and secret invariants, while respecting documented accepted risks so you do not over-police non-concerns.
- Always check **diff hygiene**: no stray debug logs, dead code, unintended formatting churn, or missing migrations.

Flag genuine principle violations as blocking items to fix before merge.

## Step 3 — Fix CI Failures at Root Cause

For every failing CI check:
1. Reproduce the failure locally (or isolate the exact environment difference from the CI logs).
2. Fix the **root cause** — never disable lint rules, skip tests, or add blind retries unless you have proven why the failure occurs.
3. If the failure is a pre-existing flaky test unrelated to this PR, verify via recent runs on the base branch, document the evidence, and do not silently mask it.

## Step 4 — Address Every Review Comment

Walk through every open review thread *(note: GitHub's REST review-comment endpoints do not expose GraphQL's `isResolved` boolean; in cloud sessions without GraphQL, treat threads without an author reply or follow-up commit addressing them as open, or query thread resolution via connected GitHub MCP tools when available)*:
- **Valid technical issue or improvement**: Implement the fix cleanly and verify it.
- **Ambiguous or product-decision comment**: Do not guess blindly — note it clearly for the author with a recommended response.
- **Comment you respectfully disagree with** (e.g. contradicts `docs/DESIGN.md` or introduces a bug): Prepare a concise, evidence-backed technical reply referencing the exact file or principle.

Keep commits clean and logical. Never force-push unless the user explicitly asks you to rebase/force-push.

## Step 5 — Final Verification Gate

Before declaring the PR merge-ready:
1. Run the repository's verification procedure (`.claude/skills/verify/SKILL.md` / `/verify` or the repo's test & build suite) on the final state.
2. Confirm the working tree is clean (`git status`), all changes are committed, and no temporary files remain.
3. Do **not** auto-merge or post public PR comments without user confirmation unless the user explicitly asked for pushing/commenting/merging in this session.

## Required Output Format

End with a concise **Merge Readiness Report**:
- **Status**: `READY TO MERGE`, `NEEDS PUSH & CI RE-RUN`, or `BLOCKED (NEEDS HUMAN DECISION)`
- **CI Fixes Applied**: each failure -> root cause -> fix -> local verification result
- **Review Threads Addressed**: checklist mapping each reviewer comment to commit/change or drafted reply
- **Principles Check**: pass/findings against initialized `docs/` files (or note if any are still uninitialized `CCFK-TEMPLATE` files)
- **Verification Evidence**: exact commands run and observed results
- **Remaining Actions for Author**: push, replies, or decisions needed
