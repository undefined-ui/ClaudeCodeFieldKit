# Routine 04 — Weekly Fuzzing & Edge-Case Crash Hunt

- **Cadence**: Weekly (Thursday morning)
- **Trigger**: Schedule (cloud scheduled task)
- **Required Connectors**: GitHub (optional: Sentry / Datadog MCP for recent unhandled exceptions)
- **Risk Level**: Low–Medium (Draft PR only; read-only against any external/prod services)

## Guardrails
- Run all fuzzing and property tests **strictly in isolated local/sandboxed test environments** — never send fuzz traffic to production or external third-party APIs.
- Respect `docs/SECURITY.md` threat boundaries when choosing targets (parsers, validators, auth/token decoders, serialization, public API boundaries, query builders).
- Open **at most 1 Draft PR** per run containing only **reproducible, proven crashes or invariant violations**, each paired with a minimal regression test and a clean fix.
- Cap runtime and diff size (**<= 10 files changed**).
- **Never push to `main`** or auto-merge.

## Prompt

```text
Run the weekly edge-case, fuzzing, and crash-hunting pass on this repository.

Goal:
Uncover real unhandled exceptions, panics, infinite loops, boundary bugs, or security-relevant parser failures on high-risk input surfaces — and fix them with minimal regression tests.

Process:
1. Read docs/SECURITY.md (if present) and recent commits from the last 14 days to pick 2–4 high-value input boundaries (parsers, API/CLI input validators, webhook/token handlers, file/URL processors, state transitions). If Sentry or Datadog is connected, also check recent unhandled exception patterns.
2. Design targeted fuzzing / property-based / adversarial boundary tests (using the repo's native stack: e.g., fast-check, hypothesis, go test -fuzz, cargo-fuzz/proptest, or a structured boundary harness testing empty/null, huge payloads, malformed UTF-8, unicode edge cases, boundary integers, nested structures, and concurrent/out-of-order inputs). Run strictly offline/locally — never hit external or production endpoints.
3. For every genuine crash, panic, hang, or invariant violation discovered:
   - Minimize the failing input to the smallest reproducible case
   - Confirm it represents a real bug (not an intentionally rejected invalid state)
   - Write a permanent regression test in the repo's test suite
   - Implement the clean root-cause fix
4. Run the full test suite and end-to-end verification (.claude/skills/verify-project/SKILL.md if present). Clean up any temporary fuzz corpora or scratch files before committing.
5. If no genuine crashes or bugs are found, exit cleanly with a brief summary of surfaces tested and inputs exercised. Do not open a PR just to add noisy tests.
6. Otherwise, open a Draft PR titled "fix: edge-case crashes found by weekly fuzz pass (<YYYY-MM-DD>)" with:
   - Surfaces tested
   - Each bug found: minimal repro input, failure mode, root cause, and fix
   - Regression tests added and full verification evidence
```
