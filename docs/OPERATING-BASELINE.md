# GovTech Pricing Estimator - Operating Baseline & Verified Limits

**Last Verified:** 28 December 2026  
**Status:** Implemented & Enforced via `scripts/daemon-policy.json`

## 1. Active Free-Tier Model Entitlements (Measured vs. Configured)
| Model ID | Provider | Observed Provider Limit | Configured Safety Cap (`daemon-policy.json`) | Cost Tier |
|---|---|---|---|---|
| `google/gemini-3.5-flash-lite` | Google AI Studio | ~500 RPD (resets 00:00 PT / 08:00 UK) | **450 estimated requests/day** | £0.00 (Free Tier) |
| `google/gemini-3.1-flash-lite` | Google AI Studio | ~500 RPD (resets 00:00 PT / 08:00 UK) | **450 estimated requests/day** | £0.00 (Free Tier) |

> **Note on Historic Figures:** Earlier docs cited 325, 650, or 1,000 RPD based on initial entitlement assumptions and uncalibrated glyph-counting estimates. Request counts inferred from CLI output markers (`→`, `←`, `✱`) are explicitly labelled **estimated** until provider response headers are exposed.

## 2. Hard Financial & Execution Guardrails
- **Fail-Closed Allowlist:** Only `google/gemini-3.5-flash-lite` and `google/gemini-3.1-flash-lite` are permitted in unattended daemon runs; any Azure or paid model causes an immediate startup abort before inference.
- **Run Budget:** Maximum **3 stories per daemon session** and **65 turns per story**.
- **Evidence Provenance:** Every `READY FOR REVIEW` branch requires a current-run `<id>.webm` video, a matching `specs/reviews/videos/<id>-manifest.json` (`storyId`, `commitSha`, `timestamp`, `sizeBytes`), green `dotnet build` / `dotnet test` / `lint` / `ng build` / `test:e2e`, and verified `git commit` exit code `0`.
