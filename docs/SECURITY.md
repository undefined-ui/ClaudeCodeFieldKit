# Security Principles & Threat Model

<!--
  PURPOSE: Give both engineers and Claude Code an explicit threat model and
  non-negotiable security invariants inside the repository. Used during feature
  design, PR review (/pr-steward), and security-sensitive routines.
  Tip: Run /init-principles (or /ccfk:init-principles) to map your real auth
  layers, trust boundaries, and crown-jewel assets.
-->

## 1. Crown-Jewel Assets (What We Must Protect)
<!-- List the highest-impact data and capabilities in this system. -->
1. **User & tenant data**: _e.g., customer records, documents, private workspace data in Postgres / S3._
2. **Credentials & secrets**: _e.g., API keys, OAuth tokens, signing keys, webhook secrets, DB credentials._
3. **Privileged actions**: _e.g., billing/payouts, role changes, data export/deletion, code execution._
4. **System availability & integrity**: _e.g., preventing unauthorized writes, supply-chain tampering, or unbounded cost amplification._

## 2. Trust Boundaries
<!-- Identify every boundary where untrusted input crosses into a trusted zone. -->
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
- **Prompt / indirect injection (for AI-enabled apps)**: Untrusted user or external text attempting to trigger unauthorized tool calls or exfiltrate private context.
- **Compromised dependency or leaked secret**: Malicious package update, secrets committed to git, or tokens leaked in logs/client bundles.

## 4. Non-Negotiable Security Invariants
Every PR and routine must uphold these invariants without exception:
1. **Default-deny authorization**: Every non-public endpoint or action explicitly checks both authentication (who) and authorization (can they act on *this* resource in *this* tenant).
2. **Parameterized queries only**: Never interpolate untrusted strings into SQL, shell commands, HTML templates, or file paths.
3. **Secrets stay out of code, client bundles, and logs**: Load secrets exclusively from environment/secret managers; never commit `.env` files or print secret values in errors or telemetry.
4. **Safe redirects, uploads, and outbound fetches**: Validate redirect targets against an allowlist; restrict file upload size/type and store outside web root; block private/metadata IP ranges (`169.254.169.254`, RFC1918) on user-supplied URLs (SSRF).
5. **Least privilege everywhere**: Database users, cloud IAM roles, API tokens, and MCP connectors hold only the minimum permissions required.

## 5. High-Risk Changes Requiring Extra Scrutiny
Changes touching any of the following require explicit human security review before merge:
- Authentication, session management, OAuth/SSO, or permission checks
- Database tenant isolation, row-level security, or cross-org queries
- Cryptography, webhook signature verification, or token generation
- Billing, payouts, quotas, or privilege escalation paths
- New external dependencies, CI workflow permissions, or shell/code execution paths
