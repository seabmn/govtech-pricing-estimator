# GovTech Pricing Estimator — Consolidated Chat Resume & Bootstrap Context

> **Attach this file + `specs/mockups/MOCKUP-DECISIONS.md` to start any new chat session with full context.**

## 1. Environment, Governance & Operational Rules
- **Repo:** `E:\dev\govtech-pricing-estimator` (`origin/master`) | **Starter Template:** `E:\dev\govtech-agentic-starter`
- **Stack:** `.NET 10` Clean Architecture (`Pricing.Domain`, `Pricing.Application`, `Pricing.Infrastructure`, `Pricing.Api`, `Pricing.Tests`), `SQL Server 2025` (`localhost`) + SQLite CI fallback, `Angular 22` (Signals + standalone components), official `govuk-frontend` + Global Design System (`specs/design/DESIGN-SYSTEM.md`), trilingual `en-GB`/`cy-GB`/`gd-GB`, and `Playwright` + `@axe-core/playwright`.
- **Hard Operational Rules:**
  1. **Zero-Spend (`£0.00`) Model Policy:** Use ONLY free-tier `google/gemini-3.1-flash-lite` (spec refinement & critics) and `google/gemini-3.5-flash-lite` (coding & escalations). Never enable paid Azure models (`azure/gpt-41*`).
  2. **PowerShell Discipline:** Wrap multi-line scripts in `& { $ErrorActionPreference = "Stop"; ... }`, use pure ASCII `\uXXXX` escapes (never literal UTF-8/curly quotes), and never combine git/repo mutations with daemon runs in the same block.
  3. **Verify Artifacts, Never Trust Blind Claims:** Confirm `git diff --stat`, `dotnet test`, `ng build`, and `.webm` walkthroughs before merging.

## 2. Current Milestone State (31 Dec 2026)
- **Merged on `master`:** `AB-1042`–`AB-1069`, `AB-1075` (UK South Azure Bicep IaC + SPA fallback), `AB-1085` (WebApplicationFactory + SQLite CI + FsCheck), `AB-1087`–`AB-1091`, `AB-1094`, `AB-1096` (Global Design System applied to live Angular app).
- **Locked Design & Feature Mockups (`specs/mockups/MOCKUP-DECISIONS.md`):**
  - `specs/design/DESIGN-SYSTEM.md`, `_design-tokens.scss`, `components.css`, `DESIGN-BRIEF.md`.
  - Wave 1 (`wave1-commercial-margin.html`): **Variant B** (Expandable Phase Accordions + Optional Payment Milestones Toggle + Grand Summary Footer).
  - Wave 2 (`wave2-raci-auditor.html`): **Concept 2** (Compact RACI Ledger + Single Top Assignment Bar + Multi-Role `R`/`C`/`I` Chips + Single `A` + Dynamic `/api/roles` + Live AI Governance Auditor; NO bulk-fill Accountable).
  - Wave 3 (`wave3-compare-assure-copilot.html` & `ab1084-copilot-variants.html`): `/compare`, `/assure` 8-rule scorecard, and **Variant B + C** (`Global Slide-Over Co-Pilot Drawer` + `Matched Archive Sources`).
- **4-Wave Epic & Slice Queue (`backlog/queue.json`):**
  - **Wave 1 (`epic/AB-1052-commercial-core`):** `AB-1101` (Editable Draft Rate Cards), `AB-1100` (Re-Price to Latest Rate Card), `AB-1052` (Margin Sandbox), `AB-1053` (T&M vs Fixed Price). Release via `.\scripts\merge-epic.ps1 -EpicBranch epic/AB-1052-commercial-core`.
  - **Wave 2 (`epic/AB-1054-raci`):** `AB-1054A` -> `AB-1054B` -> `AB-1054C` -> `AB-1054D`.
  - **Wave 3 (`master` + `epic/AB-1084-copilot`):** `AB-1055` (Export), `AB-1058` (`/compare`), `AB-1077` (`/assure`), `AB-1062` (MCP Server), `AB-1084` (AI Bid Co-Pilot + 40-Doc Historical Corpus).
  - **Wave 4 (`master`):** `AB-1099` (Audit Snapshot Restore), `AB-1063` (Schedules & Milestones), `AB-1086` (Unified Coverage), `AB-1102` (Stakeholder `/roadmap` AI Ideation).

## 3. Daily Commands
- **Start Unified Orchestrator (`idea -> draft` or `pending -> epic/*`):** `.\scripts\run-daemon.ps1 -MaxStories 3`
- **Graceful Abort (2s Response):** `New-Item -Path "overnight-logs\STOP" -ItemType File -Force`
- **Promote Approved Draft Spec:** `.\scripts\promote-spec.ps1 -Id AB-XXXX -Priority N`
- **Release Verified Epic to `master`:** `.\scripts\merge-epic.ps1 -EpicBranch epic/<name>`
- **Validate Harness AST & Policy:** `powershell -ExecutionPolicy Bypass -File "tests\harness.tests.ps1"`
