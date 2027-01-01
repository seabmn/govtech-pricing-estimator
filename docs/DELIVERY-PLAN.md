# GovTech Pricing Estimator — Persistent Delivery & Training Plan

> **Purpose:** Single source of truth across chat sessions and daemon runs so unplanned debugging never derails priorities or architecture decisions.

## 1. Core Training & R&D Objectives (Priority Order)
1. **RPD Efficiency (£0.00 Free Tier):** Maximize completed, verified stories per daily request budget (`gemini-3.5-flash-lite` + `gemini-3.1-flash-lite`).
2. **Minimize Human Babysitting Time:** Coach agents via scoped `.opencode/agents/*.md` definitions and `queue.json` notes rather than writing complex PowerShell workarounds or hand-fixing code.
3. **Machine Execution Time is Cheap:** Unattended test/E2E runs overnight or during breaks are fine as long as sessions self-heal and don't thrash.
4. **Pragmatic Free-Tier Compromise:** Interactive HTML mockups (`specs/mockups/*.html`) are designed collaboratively in chat (`MOCKUP-DECISIONS.md`) rather than burning `flash-lite` quota on layout invention.

## 2. Architecture & Agent Operating Model
- **Daemon Role (`scripts/run-daemon.ps1`):** Keep as a simple state-machine orchestrator (`read queue -> spawn assigned agent -> run deterministic gates -> update queue`).
- **Pipeline Stages:**
  1. `idea` -> `spec-refiner.md` <-> `spec-critic.md` -> `draft` (Gherkin + granular `<Resource>.<Action>` RBAC).
  2. `blueprint_pending` *(next harness addition)* -> `solution-architect.md` <-> `arch-critic.md` -> `specs/blueprints/<ID>-blueprint.md` (DB schema, EF migration plan, REST API contract & `ProblemDetails` designed *before* backend coding).
  3. `pending` (`backend`) -> `backend-builder.md` (`.NET 10`, EF Core 10, SQL Server 2025, `MOCKUP-DECISIONS.md`; strictly no `src/client/` edits).
  4. `pending` (`frontend`) -> `frontend-builder.md` (`Angular 22`, `govuk-frontend`, `DESIGN-SYSTEM.md`, trilingual `i18n.ts`, dual-viewport Playwright + `axe-core`).
  5. `review-gate.md`: Black-box QA/visual frame audit (`utilityModel` = `gemini-3.1-flash-lite`).

## 3. Active Wave Roadmap & Current Status
- **Wave 0 (Merged on `master`):** Core `.NET 10` + `Angular 22` + `govuk-frontend` foundation (`AB-1042`–`AB-1096`), `NetArchTest` (`AB-1068`), `MigrationSafetyTests` (`AB-1069`), `WebApplicationFactory` + SQLite CI + FsCheck (`AB-1085`), Azure Bicep UK South IaC (`AB-1075`).
- **Wave 1 (`epic/AB-1052-commercial-core` — Complete on Epic, Awaiting Human Release):**
  - `AB-1101` (Editable Draft Rate Cards) — **Merged to epic**
  - `AB-1100` (Re-Price to Latest Rate Card) — **Merged to epic**
  - `AB-1052A` & `AB-1052B` (Margin Engine & Sandbox UI) — **Merged to epic**
  - `AB-1053A` & `AB-1053B` (Commercial Model Backend & UI/E2E) — **Merged to epic**
  - *Next Milestone:* Human review + `.\scripts\merge-epic.ps1 -EpicBranch epic/AB-1052-commercial-core` -> `master`.
- **Wave 2 (`epic/AB-1054-raci`):**
  - `AB-1054A` (Core RACI Persistence) — **In Progress / Gate Retry**
  - `AB-1054B` (3-Persona RBAC & Trilingual i18n) — **Draft (`blockedBy: ["AB-1054A"]`)**
  - `AB-1054C` (Rule & AI Governance Auditor) — **Draft (`spec_critic_passed`)**
  - `AB-1054D` (Unified RACI Walkthrough & Mobile Gate) — **Idea**
- **Wave 3 ("Boss Demo Wow Pack"):** `AB-1055` (Export), `AB-1058` (`/compare`), `AB-1077` (`/assure` Scorecard), `AB-1062` (MCP Server), `AB-1084` (AI Bid Co-Pilot + 40-Doc Historical Corpus).
- **Wave 4 (Assurance & Polish):** `AB-1099` (Audit Snapshot Restore), `AB-1063` (Schedules & Milestones), `AB-1086` (Unified Coverage), `AB-1102` (Stakeholder `/roadmap` AI Ideation).

## 4. Deferred Architectural & Harness Improvements (Do Not Forget)
- **Dynamic Scenario-Proportional Playwright `bash` Timeout:** Update `.opencode/agents/frontend-builder.md` and `scripts/daemon-policy.json` so builders compute `timeout = max(300000, Scenarios × Viewports × AvgStepHoldMs × (1 + Contingency%))` (e.g., `Scenarios × 2 × 18000 × 1.35`) when invoking `npm run test:e2e`, preventing OpenCode's default `120000 ms` shell cap from killing dual-viewport walkthroughs mid-run.
- **Dynamic Scenario + Milestone-Aware Wall-Clock Watchdog (`scripts/run-daemon.ps1`):** Keep the 180s idle watchdog and 6x loop breaker fast, but compute initial story wall-clock budget from scenario count (`15 min + Scenarios × 2 min`) and automatically extend by **+10 minutes** (up to a 45-minute hard cap) whenever `Build succeeded`, `Passed!  - Failed:     0`, `Application bundle generation complete`, or `1 passed` appears in the live log, plus require `specs/reviews/<ID>-progress.md` checkpoints.
- **Calibrate Quota Heuristic (`$stepCount * 1`):** Update `scripts/run-daemon.ps1` to count `1` estimated request per assistant tool turn instead of `5` (since OpenCode uses 1 HTTP turn per tool call and `[QUOTA BREAKER]` already catches real `RequestsPerDay` 429s in 2 seconds).
- **Upfront API & Schema Blueprint Stage (`blueprint_pending`):** Wire existing `solution-architect.md` <-> `arch-critic.md` into `run-daemon.ps1` so upcoming backend/fullstack stories get a reviewed DB schema + REST API contract (`specs/blueprints/<ID>-blueprint.md`) before `backend-builder` starts.
- **OWASP & Dependency Security Sweep:**
  - *Goal:* Automated check for OWASP Top 10 flaws (IDOR, missing `AuthorizeAsync` / `X-Active-Persona` checks, mass assignment, secret leaks, CORS/headers) plus `dotnet list package --vulnerable` and `npm audit`.
  - *Open Design Decision:* Decide whether to run as a **final `epic/* -> master` release gate** or a **nightly full-suite + security sweep agent**, and baseline/resolve existing transitive `npm audit` advisories first so they don't block feature slices.
