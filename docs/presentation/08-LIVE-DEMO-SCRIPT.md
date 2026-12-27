# 08 — Live Demo & Walkthrough Runbook (10 Minutes)

> **Offline Safety**: If conference-room Wi-Fi or local SQL Server is unavailable, every visual milestone has archived Before/After screenshots (`specs/archive/reviews/assets/`) and per-scenario Playwright `.webm` clips (`specs/reviews/videos/`).

1. **Minute 0–2 — The Problem & Governance Repo (`README.md` & `AGENTS.md`)**: Show how 60 lines of versioned repository rules (`AGENTS.md` + `.opencode/standards/`) replace fragile mega-prompts and govern both GitHub Copilot and OpenCode CLI.
2. **Minute 2–5 — Live Trilingual GDS App (`/builder`, `/rate-card`, `/estimates`)**:
   - Switch personas (`CommercialDirector` -> `DeliveryManager` -> `BidViewer`) to demonstrate server-side RBAC enforcement (`403` RFC 7807 `ProblemDetails`) and UI adaptation.
   - Switch runtime UK locales (`en-GB` -> `cy-GB` Cymraeg -> `gd-GB` Gàidhlig) with live GBP formatting and zero page reload.
3. **Minute 5–7 — Auditable Evidence (`REVIEW_PACK.md` + `.webm` Walkthroughs)**: Open an archived `REVIEW_PACK.md` in VS Code preview (`Ctrl+Shift+V`) showing the Gherkin diff, `git diff --stat`, `SonarAnalyzer`/`NetArchTest` gates, and Before/After screenshots.
4. **Minute 7–9 — Hard-Learned Lessons (`02` & `05`)**: Highlight the real bugs caught by human review (`409 Conflict` on `v1.0` rate card, silent empty audit buttons, `250K TPM` parallel crashes) and the deterministic gates built to prevent them.
5. **Minute 9–10 — Leveling Up (`07` + `govtech-agentic-starter`)**: Show Path A (self-guided kata) and Path B (cloning `govtech-agentic-starter` for a new business domain).
