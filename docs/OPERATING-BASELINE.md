# GovTech Pricing Estimator - Operating Baseline & Verified Limits

**Last Verified:** 29 December 2026  
**Status:** Implemented & Enforced via `scripts/daemon-policy.json`

## 1. Active Free-Tier Model Entitlements (Measured vs. Configured)
| Model ID | Provider | Observed Provider Limit | Configured Safety Cap (`daemon-policy.json`) | Cost Tier |
|---|---|---|---|---|
| `google/gemini-3.5-flash-lite` | Google AI Studio | ~500 RPD (resets 00:00 PT / 08:00 UK) | **450 estimated requests/day** | £0.00 (Free Tier) |
| `google/gemini-3.1-flash-lite` | Google AI Studio | ~500 RPD (resets 00:00 PT / 08:00 UK) | **450 estimated requests/day** | £0.00 (Free Tier) |

> **Note on Historic Figures:** Earlier docs cited 325, 650, or 1,000 RPD based on initial entitlement assumptions and uncalibrated glyph-counting estimates. Request counts inferred from CLI output markers (`→`, `←`, `✱`) are explicitly labelled **estimated** until provider response headers are exposed.

## 2. Hard Financial, Process & Execution Guardrails
- **Fail-Closed Allowlist & Startup Preflight:** Only `google/gemini-3.5-flash-lite` and `google/gemini-3.1-flash-lite` are permitted (`Test-DaemonPolicy` + 1-turn `Test-ProviderPreflight` with `User` env auto-hydration).
- **Supervised Child Process (`Invoke-OpenCodeSupervised`):** Streams live `stderr`/`stdout` with 30s heartbeats, polls `overnight-logs/STOP` every 2 seconds for graceful abort, enforces a **180s output-idle watchdog** (`session_resume`), and enforces a **15-minute per-story wall-clock cap**.
- **Story-Type Verification Profiles (`daemon-policy.json`):** Supports `fullstack` (.NET + Angular + Playwright `SHA-256` video manifest), `backend` (.NET build + tests), and `infra` (IaC + review pack) without hardcoded story logic in `run-daemon.ps1`.
- **Transactional State & Crash Recovery:** `Write-JsonAtomic` uses `[System.IO.File]::Replace` with `.bak` preservation, `try/catch/finally` reverts `in_progress` items on unclean exit, and `Write-StoryHandoff` writes zero-token `specs/reviews/<ID>-handoff.md` diagnostic snapshots.
