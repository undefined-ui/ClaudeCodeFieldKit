---
name: pr-steward
description: Stewards a pull request all the way to merge-ready state by diagnosing and fixing CI failures at root cause, addressing every review comment, checking the diff against docs/PRODUCT.md, docs/DESIGN.md, and docs/SECURITY.md, and running full verification.
when_to_use: Use when taking an open pull request from draft or review to merge-ready, fixing red CI on a PR, resolving reviewer feedback, or performing a final pre-merge audit.
argument-hint: "[pr-number | branch-name]"
disable-model-invocation: true
---

# PR Steward — Take a Pull Request to Merge-Ready

Your job is to shepherd a pull request all the way to a clean, verified, merge-ready state — fixing root causes rather than patching symptoms.

Target PR: `$ARGUMENTS` (if omitted, detect the PR for the current branch via `gh pr view`).

---

## Step 1 — Gather Complete PR State

Inspect the PR thoroughly before making any edits:
1. Read PR metadata, description, linked issues, base branch, and mergeability (`gh pr view`).
2. Read the full diff against the base branch (`gh pr diff`) and check whether the branch is behind `main` / base.
3. Inspect every CI check and workflow run (`gh pr checks`); for any failed or flaky check, fetch the actual failing logs (`gh run view --log-failed`).
4. Read **all** review comments, inline threads, and top-level reviews (both human reviewers and automated review bots).
5. Read `docs/PRODUCT.md`, `docs/DESIGN.md`, and `docs/SECURITY.md` if they exist in the repository.

## Step 2 — Audit Against Repository Principles

Review the PR diff against the repo's documented principles (and sound engineering judgment if docs are absent):
- **Product (`docs/PRODUCT.md`)**: Does the change match the stated user outcome and avoid scope creep / non-goals?
- **Design (`docs/DESIGN.md`)**: Does it respect module boundaries, API contracts, error handling, and naming conventions?
- **Security (`docs/SECURITY.md`)**: Are authN/authZ, tenant isolation, input validation, and secret handling intact? Any new attack surface?
- **Diff Hygiene**: Any stray debug logs, dead code, unintended formatting churn, missing migrations, or unpinned dependencies?

Flag any principle violation as a blocking item to fix before merge.

## Step 3 — Fix CI Failures at Root Cause

For every failing CI check:
1. Reproduce the failure locally (or isolate the exact environment difference from the CI logs).
2. Fix the **root cause** — never disable lint rules, skip tests, or add blind retries unless you have proven why the failure occurs.
3. If the failure is a pre-existing flaky test unrelated to this PR, confirm via recent CI history on the base branch, document the evidence, and do not silently mask it.

## Step 4 — Address Every Review Comment

Walk through every unresolved review thread:
- **Valid technical issue or improvement**: Implement the fix cleanly and verify it.
- **Ambiguous or product-decision comment**: Do not guess blindly — note it clearly for the author with a recommended response.
- **Comment you respectfully disagree with** (e.g. contradicts `docs/DESIGN.md` or introduces a bug): Do not ignore it; prepare a concise, evidence-backed technical reply referencing the exact file/principle.

Keep commits clean and logical. Never force-push unless the user explicitly asks you to rebase/force-push.

## Step 5 — Final Verification Gate

Before declaring the PR merge-ready:
1. Run the repository's full verification procedure (`.claude/skills/verify-project/SKILL.md` / `verify` skill) on the final state.
2. Confirm working tree is clean (`git status`), all changes are committed, and no temporary files remain.
3. Do **not** auto-merge or post public PR comments without user confirmation unless the user explicitly requested pushing/commenting/merging in this session.

## Required Output Format

End with a concise **Merge Readiness Report**:
- **Status**: `READY TO MERGE`, `NEEDS PUSH & CI RE-RUN`, or `BLOCKED (NEEDS HUMAN DECISION)`
- **CI Fixes Applied**: each failure -> root cause -> fix -> local verification result
- **Review Threads Addressed**: checklist mapping each reviewer comment to commit/change or drafted reply
- **Principles Check**: pass/findings against `PRODUCT.md`, `DESIGN.md`, `SECURITY.md`
- **Verification Evidence**: exact commands run and observed results
- **Remaining Actions for Author**: push, reply, or decisions needed
