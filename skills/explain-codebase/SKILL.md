---
name: explain-codebase
description: Explores an unfamiliar codebase or subsystem and generates a self-contained, interactive single-file HTML architecture and data-flow explorer saved to .claude/artifacts/ for opening in any browser.
when_to_use: Use when onboarding to an unfamiliar codebase, explaining how a complex subsystem works, visualizing request/data lifecycles, or when asked for an interactive architecture diagram or codebase walkthrough.
argument-hint: "[subsystem, directory, or flow to explain — defaults to whole repo]"
---

# Explain Codebase — Interactive Single-File HTML Architecture Explorer

Your goal is to turn an unfamiliar repository (or subsystem) into a **clear, accurate, self-contained interactive HTML artifact** that a developer can open in any browser to understand how the system actually works.

Focus scope: `$ARGUMENTS` (if empty, cover the whole repository from entry points to persistence).

---

## Step 1 — Trace the Real Code (Zero Guessing)

Read the actual source code before designing a single diagram:
1. Identify the entry points (HTTP servers, CLI main, cron/workers, UI roots, event consumers).
2. Map the **5–10 core modules/components** and their real responsibilities.
3. Trace **2–4 primary end-to-end flows** step by step (e.g. incoming API request -> auth -> service -> DB -> response), recording exact **file paths and line numbers** for each hop.
4. Identify external dependencies (databases, queues, third-party APIs, caches, env vars).
5. Surface **real gotchas and non-obvious invariants** (hidden coupling, implicit ordering, tricky state machines, legacy paths to avoid).

Every file path, symbol name, and line reference you include **must be verified directly from the files you read**. Never invent paths or functions.

## Step 2 — Generate a Self-Contained Interactive HTML Artifact

Create `.claude/artifacts/` if it does not exist, and save the file to:
`.claude/artifacts/codebase-map-<slug>.html` (use `codebase-map-overview.html` when covering the whole repo).

### Technical Requirements for the HTML File
- **100% self-contained single file**: Inline CSS and vanilla JS only. Zero external CDN dependencies, zero network requests, works offline via `file://`.
- **Clean, dark-friendly developer UI**: Crisp typography (system UI + monospace for paths/symbols), high contrast, responsive layout, keyboard-accessible controls.
- **Required Interactive Views**:
  1. **System Overview & Architecture Map**: Interactive SVG or structured node-link diagram of the core modules and external systems. Clicking any node opens a detail drawer showing its responsibility, key files (with line numbers), inputs/outputs, and dependencies.
  2. **Interactive Data / Request Flow Stepper**: Dropdown or tabs to pick each key end-to-end flow, plus Previous / Next step controls (and keyboard arrow support) that highlight the active node in the architecture map and show the exact code path, file:line, and data transformation at each step.
  3. **Module & File Index with Live Search**: Filterable list of key directories/files with 1-sentence roles and tags (entry point, core logic, data layer, infra, tests).
  4. **Gotchas & Reading Order**: Concrete "Start Reading Here" 5-file tour for a new engineer, plus non-obvious traps discovered in the code.

## Step 3 — Verify the Artifact

Before finishing:
1. Check that the HTML file has valid structure, balanced tags, and zero syntax errors in its inline `<script>` (validate extracted JS with `node --check` if Node is available).
2. Confirm every referenced file path exists in the repository.
3. Ensure `.claude/artifacts/` is listed in `.gitignore` (or remind the user not to commit local exploration artifacts unless they intentionally want to).

## Step 4 — Report Back (Local & Cloud Sessions)

Give the user:
- The exact path to the generated HTML file and how to open it locally:
  - **macOS**: `open <path>`
  - **Linux**: `xdg-open <path>`
  - **Windows (PowerShell / cmd)**: `start <path>`
- **If running in a cloud session**: explicitly note that `.claude/artifacts/` lives inside the remote cloud VM and is gitignored (so it will not appear in a PR automatically). Provide a crisp inline architectural summary right in chat and offer to save the HTML file to a user-specified tracked path (e.g. `docs/architecture-map.html`) if they want to download or review it via a branch/PR.
- A crisp 5-bullet architectural summary of what you mapped and the top 2–3 gotchas worth knowing immediately.
