# Routine 04 — Weekly Fuzzing & Edge-Case Crash Hunt

- **Cadence**: Weekly (Thursday morning)
- **Trigger**: Schedule (cloud scheduled task)
- **Recommended Connectors**: GitHub (optional: Sentry / Datadog)
- **Risk Level**: Low–Medium (Draft PR only for non-security bugs; private reporting for security vulnerabilities)

## Prompt (Copy & Paste)

```text
Hunt for real unhandled exceptions, panics, hangs, and boundary bugs on high-risk input surfaces (parsers, validators, decoders, serializers, public API/CLI boundaries) informed by docs/SECURITY.md (skip docs/SECURITY.md if it still contains the CCFK-TEMPLATE marker) and recent commits. Run all fuzzing and property/boundary tests strictly offline in isolated local sandboxes — never send fuzz traffic to production or external APIs.

For every genuine non-security crash or bug: minimize the reproducer, add a permanent regression test, and implement a clean root-cause fix.

Security disclosure rule:
- If you discover a security-relevant crash or exploitable vulnerability in a public repository, do NOT open a public Draft PR containing an exploit reproducer. Stop, keep the reproducer private/local, and output a concise private summary suitable for a GitHub Security Advisory.

Safety & output rules:
- For non-security bugs, work on a dated branch claude/fuzz-crash-fixes-<YYYY-MM-DD> and open at most one Draft PR (<= 10 files changed). If an open Draft PR from a prior run of this routine already exists, update that branch/PR instead of opening a second one. Never push to main or auto-merge.
- Run .claude/skills/verify/SKILL.md or the repository's full test suite and clean up temporary fuzz corpora before committing.
- If no genuine bugs are found, exit cleanly without opening a PR.
```
