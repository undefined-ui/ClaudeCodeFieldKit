<!-- CCFK-TEMPLATE: Uninitialized starter template. Run /init-principles to replace with your project's real principles. -->
# Security Principles & Threat Model

<!--
  PURPOSE: Give both engineers and Claude Code an explicit threat model —
  what MUST be protected AND what is safe to move fast on without paranoia.
  Run /init-principles (or /ccfk:init-principles) to replace this template
  with your real auth layers, trust boundaries, and accepted risks.

  GITHUB NOTE: GitHub may surface docs/SECURITY.md on your repository's
  Security Policy tab. If you already maintain a public vulnerability
  disclosure policy, either keep your disclosure contact at the top of this
  file or store your internal threat model at docs/THREAT_MODEL.md.
-->

## 1. Crown-Jewel Assets (What We Must Protect)
1. **User & tenant data**: _e.g., customer records, documents, private workspace data in Postgres / S3._
2. **Credentials & secrets**: _e.g., API keys, OAuth tokens, signing keys, webhook secrets, DB credentials._
3. **Privileged actions**: _e.g., billing/payouts, role changes, data export/deletion, code execution._
4. **System availability & integrity**: _e.g., preventing unauthorized writes, supply-chain tampering, or unbounded cost amplification._

## 2. Trust Boundaries
| Boundary | Untrusted Input | Required Enforcement at Boundary |
| --- | --- | --- |
| Public HTTP / API | Headers, body, query, cookies, uploads | Schema validation, rate limiting, authN/authZ |
| Webhooks / Callbacks | Third-party POST payloads | Cryptographic signature verification + replay window |
| Tenant / Org Scope | Resource IDs in URLs or payloads | Explicit server-side ownership/tenant check on every query |
| Background Workers / Agents | Queued jobs, external content, LLM outputs | Least-privilege credentials, output sanitization, no blind shell eval |
| Build & CI Pipeline | PRs from forks, third-party packages | Pinned actions/lockfiles, no secrets exposed to untrusted PRs |

## 3. Threat Actors & Top Attack Vectors
- **Unauthenticated external attacker**: Injection (SQL/XSS/SSRF/command), auth bypass, credential stuffing, public bucket/endpoint exposure.
- **Authenticated malicious tenant (IDOR / BOLA)**: Accessing or mutating another tenant's resources by guessing or swapping IDs.
- **Prompt / indirect injection (for AI-enabled apps)**: Untrusted external text attempting to trigger unauthorized tool calls or exfiltrate private context.
- **Compromised dependency or leaked secret**: Malicious package update, secrets committed to git, or tokens leaked in logs/client bundles.

## 4. Non-Negotiable Security Invariants
1. **Default-deny authorization**: Every non-public endpoint or action explicitly checks authentication and resource/tenant authorization.
2. **Parameterized queries only**: Never interpolate untrusted strings into SQL, shell commands, HTML templates, or file paths.
3. **Secrets stay out of code, client bundles, and logs**: Load secrets exclusively from environment/secret managers; never commit `.env` files or log secret values.
4. **Safe redirects, uploads, and outbound fetches**: Validate redirect targets against an allowlist; restrict upload size/type; block private/metadata IP ranges (`169.254.169.254`, RFC1918) on user-supplied URLs (SSRF).
5. **Least privilege everywhere**: Database users, IAM roles, API tokens, and MCP connectors hold only the minimum permissions required.

## 5. Accepted Risks & Non-Concerns (Safe to Move Fast)
<!--
  CRITICAL FOR AI AGENTS: Without this section, Claude assumes the worst-case
  threat model everywhere and over-polices harmless internal changes. Document
  what is explicitly out of scope so Claude moves fast where it is safe.
-->
- **Local-only / developer tooling**: _e.g., Local CLI scripts and dev seeders assume a trusted developer machine; do not add auth layers or sandboxing to local build scripts._
- **Public / non-sensitive read data**: _e.g., Public docs, marketing pages, and catalog metadata are intentionally public and do not need auth checks or encryption at rest beyond platform defaults._
- **Internal trusted inputs**: _e.g., Repo-committed static config files reviewed via PR do not require untrusted-input sanitization._
- **Out-of-scope threats**: _e.g., Physical access to user devices, compromised org admin accounts, or volumetric L3/L4 DDoS (handled upstream by CDN/WAF)._

## 6. High-Risk Changes Requiring Human Security Review
Changes touching any of the following require explicit human security review before merge:
- Authentication, session management, OAuth/SSO, or permission checks
- Database tenant isolation, row-level security, or cross-org queries
- Cryptography, webhook signature verification, or token generation
- Billing, payouts, quotas, or privilege escalation paths
- New external dependencies, CI workflow permissions, or shell/code execution paths
