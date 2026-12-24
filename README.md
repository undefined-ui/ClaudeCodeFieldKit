# Claude Code Field Kit (CCFK)

**Less scaffolding. Stronger verification. Weekly autonomous maintenance.**

A drop-in starter kit of battle-tested Claude Code **skills**, repository **principle docs**, and **weekly cloud routines** — installable in 60 seconds as a native Claude Code plugin or copied modularly into any repository.

> **Unofficial & Independent:** Inspired by [Boris Cherny's December 23, 2026 Claude Code workflow thread](https://x.com/bcherny/status/2135821781680509089) (12 tips + key replies). Because that thread shared high-level principles rather than files, every skill, doc template, routine prompt, and installer in CCFK is written independently from scratch for real-world engineering teams. Not affiliated with or endorsed by Anthropic or Boris Cherny.

---

## Philosophy

Most teams over-invest in 800-line `CLAUDE.md` files, brittle multi-agent orchestration, and heavy code-graph MCPs — then wonder why sessions feel slow and over-constrained.

CCFK flips the ratio:

1. **Strip scaffolding first** — Delete outdated rules and noisy MCPs; re-add a rule only when the latest model repeats the exact same mistake.
2. **Give Claude a real verification loop** — One crisp, project-specific `verify-project` skill that boots the real app (browser, Docker, simulator, CLI) with zero mocks outperforms pages of prompt engineering.
3. **Encode principles in the repo, not in chat** — Keep `docs/PRODUCT.md`, `docs/DESIGN.md`, and `docs/SECURITY.md` right next to the code so every session, PR review, and scheduled routine shares the same decision bar.
4. **Automate weekly maintenance in the cloud** — Let Claude Code Scheduled Tasks (formerly Routines) clean dead code, fix flaky CI tests, inline shipped flags, fuzz edge cases, sync docs, and tune performance while your laptop is closed.

---

## Mapping to Boris Cherny's 12 Tips (+ Key Replies)

| # | Boris's Tip / Reply | How CCFK Implements or Pairs With It |
| --- | --- | --- |
| **1** | 95% Projects, 5% Tag | Native [Claude Code Projects](https://code.claude.com/docs/en/claude-projects) + repo-committed `docs/` & `.claude/skills/` loaded across every cloud thread |
| **2** | Run everything in the cloud (no local worktrees) | All skills & routines are repo-local and cloud-session compatible (no local-only dependencies) |
| **3** | Auto mode for everything | Pairs with [Claude Code Auto mode](https://code.claude.com/docs/en/auto-mode-config); risky/destructive skills set `disable-model-invocation: true` |
| **4** | Give Claude a way to check its work (E2E without shortcuts + `verify.md`) | [`skills/verify/SKILL.md`](./skills/verify/SKILL.md) — `bootstrap` discovers real runtime & writes `.claude/skills/verify-project/SKILL.md`; `run` requires observed evidence |
| **5** | Use Routines a ton (dead code, fuzzing, shipped flags, flaky tests, stale docs) | [`routines/`](./routines/README.md) — 6 ready-to-paste weekly prompts for Claude Code Scheduled Tasks |
| **6** | Don't micromanage; *reply: delete bloated `CLAUDE.md` & graph MCPs, re-add only recurring mistakes* | [`skills/prune-context/SKILL.md`](./skills/prune-context/SKILL.md) — audits rules & MCPs, backs up originals, strips bloat |
| **7** | Plug in tools & MCPs (GitHub, Slack, Datadog, etc.) | Skills and routines declare exact high-signal connectors (GitHub, CI, Sentry/Datadog, flag providers) while pruning noisy ones |
| **8** | Document product, design, and security principles in code | [`docs/PRODUCT.md`](./docs/PRODUCT.md), [`docs/DESIGN.md`](./docs/DESIGN.md), [`docs/SECURITY.md`](./docs/SECURITY.md) + [`skills/init-principles/SKILL.md`](./skills/init-principles/SKILL.md) |
| **9** | Automate code review, stewarding, and PR approvals | [`skills/pr-steward/SKILL.md`](./skills/pr-steward/SKILL.md) — root-cause CI fixes, review comment resolution, principle audit |
| **10** | Optimize to a numeric target (e.g. CI p90 < 5m) & keep tuning weekly | [`skills/optimize-target/SKILL.md`](./skills/optimize-target/SKILL.md) + [`routines/06-weekly-perf-target.md`](./routines/06-weekly-perf-target.md) |
| **11** | Ask Claude for explanatory videos & interactive artifacts | [`skills/explain-codebase/SKILL.md`](./skills/explain-codebase/SKILL.md) — generates a self-contained single-file HTML architecture & flow explorer |
| **12** | Push models with harder tasks as they improve | Outcomes over micromanagement across every skill and routine |

---

## 60-Second Quick Start

### Option A — Install as a Native Claude Code Plugin (Skills Only)

CCFK ships with official `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json` manifests:

```bash
claude plugin marketplace add undefined-ui/ClaudeCodeFieldKit
claude plugin install ccfk@claude-code-field-kit
```

Your 6 skills are immediately available as `/ccfk:verify`, `/ccfk:prune-context`, `/ccfk:init-principles`, `/ccfk:optimize-target`, `/ccfk:pr-steward`, and `/ccfk:explain-codebase`.

### Option B — Copy Into Any Repository with `install.sh` (Skills + Docs + Routines)

Commit CCFK directly into a repository so every teammate and every **Claude Code Project / Cloud Routine** loads it automatically:

```bash
# Install everything (skills + docs templates + weekly routines)
curl -fsSL https://raw.githubusercontent.com/undefined-ui/ClaudeCodeFieldKit/main/install.sh | bash -s -- --all

# Or install only specific modules
curl -fsSL https://raw.githubusercontent.com/undefined-ui/ClaudeCodeFieldKit/main/install.sh | bash -s -- --skills --docs

# Preview without writing any files
curl -fsSL https://raw.githubusercontent.com/undefined-ui/ClaudeCodeFieldKit/main/install.sh | bash -s -- --all --dry-run
```

Or clone locally and run:

```bash
git clone https://github.com/undefined-ui/ClaudeCodeFieldKit.git
./ClaudeCodeFieldKit/install.sh --all --target /path/to/your-repo
```

**Installer flags:** `--all`, `--skills`, `--docs`, `--routines`, `--target <dir>`, `--dry-run`, `--force` (always backs up overwritten files to `.ccfk-backup-<timestamp>/`), `--uninstall`, `--help`.

---

## Recommended Day-1 Order (10 Minutes)

1. **Audit your current scaffolding**: Run `/prune-context --audit-only` (or `/ccfk:prune-context --audit-only`) to see what in your `CLAUDE.md` and MCP config is actually slowing Claude down.
2. **Build your real E2E verification loop**: Run `/verify bootstrap`. Claude inspects your stack, starts the real app, proves an end-to-end flow live, and writes `.claude/skills/verify-project/SKILL.md`.
3. **Codify your repo's principles**: Run `/init-principles`. Claude reads your codebase, asks 5 sharp questions, and fills out `docs/PRODUCT.md`, `docs/DESIGN.md`, and `docs/SECURITY.md` with zero generic placeholders.
4. **Turn on 1–2 weekly cloud routines**: Open `claude.ai/code/routines` (or run `/schedule` in Claude Code CLI) and enable [`01-dead-code-cleanup.md`](./routines/01-dead-code-cleanup.md) and [`02-flaky-tests-root-cause.md`](./routines/02-flaky-tests-root-cause.md) as Draft-PR-only tasks.

---

## What's Inside

### 1. Six Battle-Tested Skills (`skills/`)

When installed via `install.sh`, invoke as `/<name>`. When installed via plugin, invoke as `/ccfk:<name>`.

| Skill | Invocation Example | What It Does |
| --- | --- | --- |
| **[`verify`](./skills/verify/SKILL.md)** | `/verify bootstrap`<br>`/verify run checkout flow` | **Bootstrap:** discovers how to boot and exercise the real app (browser, Docker, simulator, CLI) without mocks and writes a concise `.claude/skills/verify-project/SKILL.md`. **Run:** executes static + live E2E checks and requires observed runtime evidence before reporting `PASS`. |
| **[`prune-context`](./skills/prune-context/SKILL.md)** | `/prune-context`<br>`/prune-context --audit-only` | Audits `CLAUDE.md`, `.claude/rules/`, and MCP configs. Classifies each block as `DELETE`, `MOVE TO docs/`, `KEEP`, or `DISABLE MCP`. Backs up originals before editing. |
| **[`init-principles`](./skills/init-principles/SKILL.md)** | `/init-principles`<br>`/init-principles security` | Inspects repo architecture, auth/data boundaries, and git log; asks 5 sharp project-specific questions; generates grounded `docs/PRODUCT.md`, `DESIGN.md`, and `SECURITY.md`. |
| **[`optimize-target`](./skills/optimize-target/SKILL.md)** | `/optimize-target CI p90 < 5m`<br>`/optimize-target bundle gzip < 150KB` | Establishes a reproducible baseline, profiles real bottlenecks, iterates one hypothesis at a time gated by `verify`, reverts regressions, and outputs a before/after report. |
| **[`pr-steward`](./skills/pr-steward/SKILL.md)** | `/pr-steward`<br>`/pr-steward 418` | Takes a PR to merge-ready: diagnoses CI failures at root cause, addresses every review thread, audits diff against `docs/` principles, and runs full verification. |
| **[`explain-codebase`](./skills/explain-codebase/SKILL.md)** | `/explain-codebase`<br>`/explain-codebase billing pipeline` | Traces real code paths and generates a self-contained single-file interactive HTML architecture & data-flow explorer in `.claude/artifacts/` (zero CDN deps, works offline). |

### 2. Three Principle Doc Templates (`docs/`)

- **[`docs/PRODUCT.md`](./docs/PRODUCT.md)** — Core user, prioritized tie-breaker principles, explicit non-goals, key tradeoffs, and user-facing quality bar.
- **[`docs/DESIGN.md`](./docs/DESIGN.md)** — Module boundaries, API/data contracts, UI/CLI ergonomics, error/logging rules, and *"patterns to follow vs. legacy patterns to avoid"*.
- **[`docs/SECURITY.md`](./docs/SECURITY.md)** — Crown-jewel assets, concrete trust boundaries, threat actors & attack vectors, non-negotiable security invariants, and high-risk review triggers.

### 3. Six Weekly Cloud Routines (`routines/`)

Built for **Claude Code Scheduled Tasks** (formerly Routines) at `claude.ai/code/routines` or `/schedule`. Every routine enforces Draft-PR-only output, bounded diff size, and the repo's verification gate. See [`routines/README.md`](./routines/README.md) for setup and weekly cadence.

1. [`01-dead-code-cleanup.md`](./routines/01-dead-code-cleanup.md) — Remove provably unreachable internal code and unused dependencies.
2. [`02-flaky-tests-root-cause.md`](./routines/02-flaky-tests-root-cause.md) — Diagnose flaky tests from recent CI runs and fix root causes (no sleeps, skips, or blind retries).
3. [`03-inline-shipped-flags.md`](./routines/03-inline-shipped-flags.md) — Inline 100%-rolled-out or permanently retired feature flags and delete dead branches.
4. [`04-fuzz-and-crash-hunt.md`](./routines/04-fuzz-and-crash-hunt.md) — Sandboxed fuzzing and adversarial boundary testing on high-risk input surfaces.
5. [`05-docs-drift-sync.md`](./routines/05-docs-drift-sync.md) — Sync `README.md`, `docs/`, and `.claude/skills/` with recent code changes.
6. [`06-weekly-perf-target.md`](./routines/06-weekly-perf-target.md) — Weekly measurement-backed tuning toward a concrete numeric CI, bundle, or latency target.

---

## Repository Structure

```text
ClaudeCodeFieldKit/
├── .claude-plugin/
│   ├── plugin.json               # Official Claude Code plugin manifest (name: ccfk)
│   └── marketplace.json          # Official Claude Code marketplace catalog
├── skills/
│   ├── verify/SKILL.md           # E2E verification (bootstrap + run)
│   ├── prune-context/SKILL.md    # CLAUDE.md & MCP pruning audit
│   ├── init-principles/SKILL.md  # 5-question generator for docs/ principles
│   ├── optimize-target/SKILL.md  # Metric-driven iterative optimization
│   ├── pr-steward/SKILL.md       # PR-to-merge stewarding
│   └── explain-codebase/SKILL.md # Interactive single-file HTML architecture map
├── docs/
│   ├── PRODUCT.md                # Product principles & non-goals template
│   ├── DESIGN.md                 # Architecture & design principles template
│   └── SECURITY.md               # Threat model & security invariants template
├── routines/
│   ├── README.md                 # Setup guide & recommended weekly cadence
│   ├── 01-dead-code-cleanup.md
│   ├── 02-flaky-tests-root-cause.md
│   ├── 03-inline-shipped-flags.md
│   ├── 04-fuzz-and-crash-hunt.md
│   ├── 05-docs-drift-sync.md
│   └── 06-weekly-perf-target.md
├── install.sh                    # Modular local & remote installer with backup & uninstall
├── LICENSE                       # MIT
└── README.md
```

---

## License

[MIT](./LICENSE) — Copyright (c) 2026 Yaroslav Rudenko ([@undefinedKi](https://x.com/undefinedKi)).
