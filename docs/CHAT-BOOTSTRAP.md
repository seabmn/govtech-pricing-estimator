# Chat Bootstrap Context — GovTech Pricing Estimator (`E:\dev\govtech-pricing-estimator`)

> **Paste this file into any new AI chat session to restore full context immediately.**

## 1. Environment & Stack
- **Repo**: `E:\dev\govtech-pricing-estimator` (mirrored on private GitHub `origin/master`).
- **Tech Stack**: `.NET 10` Clean Architecture (`Pricing.Domain`, `Pricing.Application`, `Pricing.Infrastructure`, `Pricing.Api`, `Pricing.Tests`), `SQL Server 2025` (`localhost`), `Angular` (Signals + standalone components), official `govuk-frontend`, trilingual UK localization (`en-GB`, `cy-GB`, `gd-GB`), and `Playwright` + `@axe-core/playwright`.
- **Role**: Human acts strictly as **Product Owner & Principal Architect** (zero manual coding); OpenCode autonomous agents execute implementation, tests, and visual review packs in isolated git worktrees (`E:\dev\worktrees\AB-XXXX`) with isolated databases (`GovTechEstimator_ABXXXX`).
- **Strategic Goal**: Personal £0.00 R&D study on synthetic data to build an enterprise-governed autonomous delivery harness (compatible with Civica's **GitHub Enterprise Copilot** seats, **M365 Copilot** grounding, and client-funded **Azure OpenAI UK South ZDR** endpoints) ahead of returning to work on **January 11, 2027**.

## 2. Key Scripts & Control Files in This Repo
- **`scripts/run-daemon.ps1` + `backlog/queue.json`**: Hot-reloadable continuous priority daemon. Re-reads `backlog/queue.json` before every story, enforces a **65% daily RPD cap (`650` requests/model)** across `google/gemini-3.5-flash-lite` and `google/gemini-3.1-flash-lite` (reserving ~35% for interactive work), sleeps automatically until `00:02` Pacific Time (`08:02 GMT`), and runs hard PowerShell verification gates (`dotnet build --warnaserror`, `dotnet test`, `npm run lint`, `ng build`, and `[BLOCKER]`-free `REVIEW_PACK.md`) before marking `READY FOR REVIEW`.
- **`scripts/reset-dev-db.ps1`**: Drops and rebuilds local `Development` SQL Server database cleanly from `master` migrations.
- **`scripts/cleanup-merged.ps1`**: Drops orphan `GovTechEstimator_AB*` databases whose worktrees have been removed.
- **`AGENTS.md` & `.opencode/standards/*.md`**: Terse agent rules including **Hypothesis-Driven Debugging**, **3-Outcome Behavioral Coverage (Valid, Empty/Warning, Error)**, **EF Snapshot Conflict Rule**, `ANG-06`..`ANG-10` (real-backend modular Playwright specs, numeric output assertions, valid/warning/invalid button outcomes), and `UI-13`..`UI-16` (visible GDS labels, per-scenario `.webm` playlists in `specs/reviews/videos/`, double-click & 10s extendable timeout cues, true baseline `before.png`).
- **`docs/presentation/00` through `05`**: Complete January 11, 2027 executive & engineering presentation suite ready for M365 Copilot conversion into Civica corporate Word/PowerPoint templates.

## 3. Useful One-Line Commands
- **Start continuous daemon**: `.\scripts\run-daemon.ps1`
- **Inspect live daemon brief**: `Get-Content specs\reviews\BATCH-BRIEF.md`
- **Clean orphan branch DBs after merge**: `.\scripts\cleanup-merged.ps1`
- **Reset local dev DB to `master`**: `.\scripts\reset-dev-db.ps1`
