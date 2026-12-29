# GovTech Pricing Estimator — Consolidated Chat Resume & Bootstrap Context

> **Attach this file + `specs/reviews/BATCH-BRIEF.md` to start any new chat session with full context.**

## 1. Environment & Governance Architecture
- **Repo:** `E:\dev\govtech-pricing-estimator` (`origin/master`) | **Starter Template:** `E:\dev\govtech-agentic-starter`
- **Tech Stack:** `.NET 10` Clean Architecture (`Pricing.Domain`, `Pricing.Application`, `Pricing.Infrastructure`, `Pricing.Api`, `Pricing.Tests`), `SQL Server 2025` (`localhost`), `Angular` (Signals + standalone components), official `govuk-frontend`, trilingual localization (`en-GB`, `cy-GB`, `gd-GB`), and `Playwright` + `@axe-core/playwright`.
- **Role:** Human acts strictly as **Product Owner & Principal Architect**; OpenCode agents execute in isolated worktrees (`E:\dev\worktrees\AB-XXXX`) with isolated SQL Server databases (`GovTechEstimator_ABXXXX`) and isolated `API_PORT` + `E2E_PORT`.
- **Merged on `master`:** `AB-1042`–`AB-1069`, `AB-1087` (Banner Dismiss), `AB-1090` (Button Cues & Timeouts), `AB-1061` (Audit Trail & OpenTelemetry), `AB-1088` (Re-Save & Delete without 409 Conflict), and hardened P0 daemon controls (`tests/harness.tests.ps1`).
- **Ready for Review:** `AB-1063` (`feat/AB-1063-phases-schedules-milestones`).

## 2. Hardened Daemon & Zero-Cost (`£0.00`) Operations
- **Models & Limits (`scripts/daemon-policy.json`):** `google/gemini-3.5-flash-lite` and `google/gemini-3.1-flash-lite` capped at **450 estimated requests/day** each (resets `00:00 PT` / `08:00 UK`).
- **Start Supervised Run:** `.\scripts\run-daemon.ps1 -MaxStories 3` (or `-StartAfterLocal "08:05" -MaxStories 3`).
- **Graceful Abort (2s Response, Zero Data Loss):** `New-Item -Path "overnight-logs\STOP" -ItemType File -Force`
- **Validate Harness & AST Syntax:** `powershell -ExecutionPolicy Bypass -File "tests\harness.tests.ps1"`
- **Merge Verified Story to `master`:** `.\scripts\merge-branch.ps1 -Id AB-XXXX`

## 3. Next Actions
1. Inspect `specs/reviews/BATCH-BRIEF.md` and `overnight-logs/quota-state.json`.
2. Review `.webm` walkthrough video and `AB-1063-review-pack.md` for `AB-1063` (`READY FOR REVIEW`) and merge via `.\scripts\merge-branch.ps1 -Id AB-1063`.
3. Run `.\scripts\run-daemon.ps1 -MaxStories 3` to complete `AB-1089`, `AB-1052`, and `AB-1054` using the remaining ~435 free requests today.
