# Claude Code Field Kit (CCFK)

**Less scaffolding. Stronger verification. Weekly autonomous maintenance.**

A modular starter kit of Claude Code **skills**, repository **principle templates**, and **weekly cloud routine prompts** — installable as a native Claude Code plugin or copied selectively into any repository.

> **Unofficial & Independent:** Inspired by [Boris Cherny's December 23, 2026 Claude Code workflow thread](https://x.com/bcherny/status/2135821781680509089) (12 tips + replies). Because the thread shared principles rather than files, every skill, template, routine prompt, and installer in CCFK is written independently from scratch. Not affiliated with or endorsed by Anthropic or Boris Cherny.

---

## Philosophy

Many teams over-invest in 800-line `CLAUDE.md` files, brittle multi-agent orchestration, and heavy code-graph MCPs — then wonder why sessions feel slow and over-constrained.

CCFK focuses on four high-leverage primitives:

1. **Strip unnecessary scaffolding** — Audit bloated rules and noisy MCPs; keep only non-obvious repo commands and rules backed by recurring mistakes.
2. **Give Claude a real verification loop** — Bootstrap a concise, no-mocks `.claude/skills/verify/SKILL.md` so Claude boots the real app (browser, Docker, simulator, CLI) and checks observed evidence.
3. **Encode principles in the repo, not in chat** — Keep `docs/PRODUCT.md`, `docs/DESIGN.md`, and `docs/SECURITY.md` (including *accepted risks* so Claude doesn't over-police harmless work) right beside the code, with a lightweight pointer in `CLAUDE.md`.
4. **Automate weekly maintenance in the cloud** — Run Claude Code Scheduled Tasks (formerly Routines) to clean dead code, fix flaky CI tests, inline shipped flags, fuzz edge cases, sync docs, and tune performance while your laptop is closed.

---

## How CCFK Complements Built-In Claude Code Commands

Claude Code already ships powerful built-in commands. CCFK is designed to **complement**, not replace or collide with, them:

| Built-In Claude Code Command | What Built-In Does | What CCFK Adds |
| --- | --- | --- |
| `/verify`, `/run`, `/run-skill-generator` | Runs verification and can generate `.claude/skills/verify/SKILL.md` | [`verify-bootstrap`](./skills/verify-bootstrap/SKILL.md) audits or bootstraps `.claude/skills/verify/SKILL.md` (including monorepo package paths) with strict no-mocks, observed-evidence rules — without taking over the `/verify` name |
| `/doctor prompt-audit` | Diagnoses prompt/context size and configuration issues | [`prune-context`](./skills/prune-context/SKILL.md) classifies every `CLAUDE.md` section & MCP server into `DELETE / MOVE TO docs/ / KEEP / DISABLE` and backs up originals before editing |
| `/code-review`, `/steward`, `/ship` *(where available)* | Built-in review and PR workflows (not enabled in all environments) | [`pr-steward`](./skills/pr-steward/SKILL.md) audits PRs against your `docs/` principles and uses cloud-safe `gh api` REST endpoints (avoiding GraphQL 403s in cloud sessions) |
| Built-in Artifacts | Interactive artifacts in Claude UI | [`explain-codebase`](./skills/explain-codebase/SKILL.md) writes a portable, offline single-file HTML architecture & flow explorer from verified `file:line` references |
| *(No direct built-in equivalent)* | — | [`init-principles`](./skills/init-principles/SKILL.md) (5-question `docs/` generator) and [`optimize-target`](./skills/optimize-target/SKILL.md) (measurement-backed optimization loop) |

---

## Mapping to Boris Cherny's 12 Tips (+ Replies)

| # | Boris's Tip / Reply | How CCFK Pairs With or Implements It |
| --- | --- | --- |
| **1** | 95% Projects, 5% Tag | Native [Claude Code Projects](https://code.claude.com/docs/en/claude-projects); repo-committed `.claude/skills/` and a thin `CLAUDE.md` pointing to `docs/` travel with every cloud thread |
| **2** | Run everything in the cloud (no local worktrees) | `pr-steward` uses cloud-safe `gh api` REST calls; see [Cloud Sessions Note](#cloud-sessions--plugin-sync) for exact behavior |
| **3** | Auto mode for everything | Pairs with [Claude Code Auto mode](https://code.claude.com/docs/en/auto-mode-config) for routine tool approvals; interactive config-editing skills (`prune-context`, `init-principles`) stay user-invoked via `disable-model-invocation: true` |
| **4** | Give Claude a way to check its work (E2E without shortcuts in a `verify` skill) | [`skills/verify-bootstrap/SKILL.md`](./skills/verify-bootstrap/SKILL.md) proves real E2E execution live and writes `.claude/skills/verify/SKILL.md` (supports monorepo packages) |
| **5** | Use Routines a ton (dead code, fuzzing, shipped flags, flaky tests, stale docs) | [`routines/`](./routines/README.md) — 6 concise weekly prompts for Claude Code Scheduled Tasks |
| **6** | Don't micromanage; *(in thread replies: strip bloated `CLAUDE.md` & graph MCPs, re-add only recurring mistakes)* | [`skills/prune-context/SKILL.md`](./skills/prune-context/SKILL.md) — complements tip #7 by cutting noisy scaffolding while keeping high-signal connectors |
| **7** | Plug in tools & MCPs (GitHub, Slack, Datadog, etc.) | Each routine documents its recommended connectors (GitHub, CI, Sentry/Datadog, flag providers) in setup metadata |
| **8** | Document product, design, and security principles in code | [`docs/PRODUCT.md`](./docs/PRODUCT.md), [`docs/DESIGN.md`](./docs/DESIGN.md), [`docs/SECURITY.md`](./docs/SECURITY.md) + [`skills/init-principles/SKILL.md`](./skills/init-principles/SKILL.md) |
| **9** | Automate code review, stewarding, and PR approvals (e.g. `/code-review medium` & CI review) | Pairs with built-in `/code-review medium` & CI checks, plus [`skills/pr-steward/SKILL.md`](./skills/pr-steward/SKILL.md) for principle-aware PR stewarding |
| **10** | Optimize to a numeric target (e.g. CI p90 < 5m) & keep tuning weekly | [`skills/optimize-target/SKILL.md`](./skills/optimize-target/SKILL.md) + [`routines/06-weekly-perf-target.md`](./routines/06-weekly-perf-target.md) |
| **11** | Ask Claude for explanatory videos & interactive artifacts | [`skills/explain-codebase/SKILL.md`](./skills/explain-codebase/SKILL.md) — self-contained single-file HTML architecture & flow explorer |
| **12** | Push models with harder tasks as they improve | Concise, outcome-oriented prompts across skills and routines (with minimal Draft-PR safety rails for unattended cloud runs) |

---

## Quick Start

### Option A — Install as a Claude Code Plugin (Skills Only)

CCFK includes standard Claude Code plugin & marketplace manifests (`.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json`):

```bash
claude plugin marketplace add undefined-ui/ClaudeCodeFieldKit
claude plugin install ccfk@claude-code-field-kit
```

All 6 skills become available as `/ccfk:verify-bootstrap`, `/ccfk:prune-context`, `/ccfk:init-principles`, `/ccfk:optimize-target`, `/ccfk:pr-steward`, and `/ccfk:explain-codebase`.

### Option B — Copy Into a Repository with `install.sh` (Skills + Docs + Routines)

Commit CCFK directly into a repository so teammates and cloud threads pick up the skills and docs automatically:

```bash
# Install everything (skills + starter docs + weekly routines)
curl -fsSL https://raw.githubusercontent.com/undefined-ui/ClaudeCodeFieldKit/main/install.sh | bash -s -- --all

# Install only selected modules
curl -fsSL https://raw.githubusercontent.com/undefined-ui/ClaudeCodeFieldKit/main/install.sh | bash -s -- --skills --docs

# Preview without writing any files
curl -fsSL https://raw.githubusercontent.com/undefined-ui/ClaudeCodeFieldKit/main/install.sh | bash -s -- --all --dry-run

# Pin a specific tag or commit SHA via CCFK_REF
curl -fsSL https://raw.githubusercontent.com/undefined-ui/ClaudeCodeFieldKit/v1.0.1/install.sh | CCFK_REF=v1.0.1 bash -s -- --all
```

Or clone locally:

```bash
git clone https://github.com/undefined-ui/ClaudeCodeFieldKit.git
./ClaudeCodeFieldKit/install.sh --all --target /path/to/your-repo
```

**Upgrading:** Re-running `install.sh` (without `--force`) automatically updates unmodified CCFK files whose hash matches `.claude/.ccfk-manifest.tsv` while preserving any files you customized.

**Installer safety guarantees:**
- Tracks every file it writes in `.claude/.ccfk-manifest.tsv` (SHA-256 + module + path).
- Never overwrites existing files unless `--force` is passed (and always backs up differing originals to a unique `.ccfk-backup-<timestamp>-<pid>/` directory).
- `--uninstall` respects module flags (`--skills`, `--docs`, `--routines`), never removes pre-existing user files that were skipped during install, and skips user-modified files unless `--force` is passed (backing them up first).

### Cloud Sessions & Plugin Sync

- **Locally installed plugins (Option A)** do **not** automatically sync to Claude Code cloud sessions. To use CCFK skills in cloud threads, either install them repo-locally via Option B (`install.sh --skills`, committed to `.claude/skills/`) or enable the plugin in your account at `claude.ai/customize/plugins`.
- `pr-steward` uses `gh api` REST endpoints (or GitHub MCP) rather than `gh pr` GraphQL commands so it works through the cloud proxy.
- `explain-codebase` writes to `.claude/artifacts/` (local browser open on macOS/Linux/Windows); in cloud sessions it summarizes inline and offers to save to a tracked path if you want to download it via a branch/PR.

---

## Recommended Day-1 Order

*(Run the standalone slash command if installed via `install.sh`, or the `/ccfk:` prefix if installed as a plugin.)*

1. **Audit existing scaffolding first (read-only)**:
   `/prune-context --audit-only` *(plugin: `/ccfk:prune-context --audit-only`)*
2. **Bootstrap your real E2E verification recipe**:
   `/verify-bootstrap` *(plugin: `/ccfk:verify-bootstrap`)* -> proves your real app live and writes `.claude/skills/verify/SKILL.md`. Future sessions then simply run `/verify`.
3. **Replace starter `docs/` templates with real principles**:
   `/init-principles` *(plugin: `/ccfk:init-principles`)* -> replaces the `CCFK-TEMPLATE` files in `docs/` and optionally adds a 5-line pointer in `CLAUDE.md`.
4. **Enable 1–2 weekly cloud routines**:
   Open `claude.ai/code/routines` (or run `/schedule`) and start with [`01-dead-code-cleanup.md`](./routines/01-dead-code-cleanup.md) and [`02-flaky-tests-root-cause.md`](./routines/02-flaky-tests-root-cause.md).

---

## What's Inside

### 1. Six Skills (`skills/`)

| Skill | Invocation Example | Model Auto-Invoke | What It Does |
| --- | --- | --- | --- |
| **[`verify-bootstrap`](./skills/verify-bootstrap/SKILL.md)** | `/verify-bootstrap`<br>`/verify-bootstrap apps/web` | Yes | Discovers how to boot and exercise your real app without mocks, proves a flow live, and writes `.claude/skills/verify/SKILL.md` (or `<pkg>/.claude/skills/verify/SKILL.md`). |
| **[`prune-context`](./skills/prune-context/SKILL.md)** | `/prune-context --audit-only`<br>`/prune-context` | Manual only | Audits `CLAUDE.md`, `.claude/rules/`, and MCP configs into `DELETE / MOVE / KEEP / DISABLE`; backs up originals before editing. |
| **[`init-principles`](./skills/init-principles/SKILL.md)** | `/init-principles`<br>`/init-principles security` | Manual only | Inspects repo stack, auth/data boundaries, and git log; asks up to 5 targeted questions; replaces `CCFK-TEMPLATE` starters with real `docs/` principles. |
| **[`optimize-target`](./skills/optimize-target/SKILL.md)** | `/optimize-target CI p90 < 5m`<br>`/optimize-target bundle gzip < 150KB` | Yes | Establishes a statistically honest baseline (median of >=5 local runs or >=20–50 CI runs), iterates one hypothesis at a time gated by `/verify`, and reports `MET / PARTIALLY MET / NOT MET`. |
| **[`pr-steward`](./skills/pr-steward/SKILL.md)** | `/pr-steward`<br>`/pr-steward 418` | Yes | Stewards a PR to merge-ready using cloud-safe `gh api` REST calls or GitHub MCP: root-cause CI fixes, review comment resolution, and `docs/` principle audit. |
| **[`explain-codebase`](./skills/explain-codebase/SKILL.md)** | `/explain-codebase`<br>`/explain-codebase billing pipeline` | Yes | Traces verified `file:line` code paths and writes a self-contained single-file interactive HTML architecture & data-flow explorer in `.claude/artifacts/`. |

### 2. Three Principle Doc Templates (`docs/`)

Each template begins with a `<!-- CCFK-TEMPLATE ... -->` marker so `init-principles` knows to **replace** it cleanly and `pr-steward` won't enforce uninitialized placeholders:

- **[`docs/PRODUCT.md`](./docs/PRODUCT.md)** — Core user, prioritized tie-breakers, explicit non-goals, tradeoffs, and user-facing quality bar.
- **[`docs/DESIGN.md`](./docs/DESIGN.md)** — Module boundaries, API/data contracts, UI/CLI ergonomics, error/logging rules, and preferred vs. legacy patterns.
- **[`docs/SECURITY.md`](./docs/SECURITY.md)** — Crown-jewel assets, trust boundaries, attack vectors, security invariants, **Accepted Risks & Non-Concerns (Safe to Move Fast)**, and high-risk review triggers.
  *(GitHub note: GitHub may surface `docs/SECURITY.md` on your repository's Security Policy tab. If you already publish a vulnerability disclosure policy, either keep your disclosure contact at the top or store your internal threat model at `docs/THREAT_MODEL.md`.)*

### 3. Six Weekly Cloud Routines (`routines/`)

Concise, outcome-oriented prompts (~165–255 words, including embedded safety rules) for **Claude Code Scheduled Tasks** (`claude.ai/code/routines` or `/schedule`), with Draft-PR safety rules embedded directly inside each copy-pasteable prompt. Enforce hard branch limits via GitHub branch protection. See [`routines/README.md`](./routines/README.md).

1. [`01-dead-code-cleanup.md`](./routines/01-dead-code-cleanup.md) — Remove provably unreachable internal code and unused dependencies.
2. [`02-flaky-tests-root-cause.md`](./routines/02-flaky-tests-root-cause.md) — Diagnose flaky tests from 14 days of CI runs and fix root causes with real stress/repro verification.
3. [`03-inline-shipped-flags.md`](./routines/03-inline-shipped-flags.md) — Inline feature flags rolled out or retired for >= 30 days and delete dead branches.
4. [`04-fuzz-and-crash-hunt.md`](./routines/04-fuzz-and-crash-hunt.md) — Offline sandboxed fuzzing & boundary testing (with private security-advisory handling for security bugs in public repos).
5. [`05-docs-drift-sync.md`](./routines/05-docs-drift-sync.md) — Sync `README.md`, `docs/`, and `.claude/skills/` with recent code changes.
6. [`06-weekly-perf-target.md`](./routines/06-weekly-perf-target.md) — Weekly measurement-backed tuning toward a configured numeric target (stops immediately if placeholder isn't customized).

---

## Repository Structure

```text
ClaudeCodeFieldKit/
├── .claude-plugin/
│   ├── plugin.json                    # Standard Claude Code plugin manifest (name: ccfk)
│   └── marketplace.json               # Standard Claude Code marketplace catalog
├── .github/workflows/ci.yml           # Automated CI (installer tests, YAML/JSON/link checks)
├── assets/icon.png                    # Plugin listing icon
├── skills/
│   ├── verify-bootstrap/SKILL.md      # Bootstraps .claude/skills/verify/SKILL.md
│   ├── prune-context/SKILL.md         # CLAUDE.md & MCP pruning audit
│   ├── init-principles/SKILL.md       # Up-to-5-question generator for docs/ principles
│   ├── optimize-target/SKILL.md       # Metric-driven iterative optimization
│   ├── pr-steward/SKILL.md            # Cloud-safe PR-to-merge stewarding
│   └── explain-codebase/SKILL.md      # Interactive single-file HTML architecture map
├── docs/
│   ├── PRODUCT.md                     # Starter template (CCFK-TEMPLATE)
│   ├── DESIGN.md                      # Starter template (CCFK-TEMPLATE)
│   └── SECURITY.md                    # Starter template + Accepted Risks (CCFK-TEMPLATE)
├── routines/
│   ├── README.md                      # Setup guide & recommended weekly cadence
│   ├── 01-dead-code-cleanup.md
│   ├── 02-flaky-tests-root-cause.md
│   ├── 03-inline-shipped-flags.md
│   ├── 04-fuzz-and-crash-hunt.md
│   ├── 05-docs-drift-sync.md
│   └── 06-weekly-perf-target.md
├── tests/test_install.sh              # Automated installer test suite (incl. curl | bash)
├── install.sh                         # Modular local & remote installer with manifest uninstall
├── CHANGELOG.md
├── LICENSE                            # MIT
└── README.md
```

---

## License

[MIT](./LICENSE) — Copyright (c) 2026 Yaroslav Rudenko ([@undefinedKi](https://x.com/undefinedKi)).
