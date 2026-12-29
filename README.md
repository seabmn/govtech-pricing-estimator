# GovTech Commercial Pricing & Bid Estimator

An enterprise-grade UK Public Sector / GDS commercial pricing and bid assurance platform built with **.NET 10**, **SQL Server 2025**, **Angular**, and the official **GOV.UK Design System (`govuk-frontend`)**—engineered using a governed autonomous agentic workflow with mandatory human Product Owner sign-off.

## Executive & Engineering Presentation Suite (Audience-Ordered)
- **[00 — M365 Copilot Deck & Whitepaper Blueprint](docs/presentation/00-M365-COPILOT-DECK-OUTLINE.md)**: Ready-to-paste prompts and index for generating branded Civica `.pptx`/`.docx` deliverables.
- **[01 — Executive Brief (Leadership & Commercial)](docs/presentation/01-EXECUTIVE-BRIEF.md)**: Control Plane vs. Data Plane thesis, Greenfield vs. Brownfield velocity curve (`Merged Stories/Day`), and Civica estate mapping.
- **[02 — Architecture & Governance (Architects & Assurance)](docs/presentation/02-ARCHITECTURE-AND-GOVERNANCE.md)**: Clean Architecture (`NetArchTest`), non-destructive EF migration gates, transactional audit ledger, and 31,800-test pyramid alignment.
- **[03 — Product Owner Workflow (Delivery Leads & POs)](docs/presentation/03-PRODUCT-OWNER-WORKFLOW.md)**: Zero-IDE governance loop, 3-outcome Gherkin specs, `.webm` walkthrough review, and `- [x]` sign-off gates.
- **[04 — Practitioner Field Guide (Engineers & QA)](docs/presentation/04-PRACTITIONER-FIELD-GUIDE.md)**: Quota physics (`RPM`/`TPM`/`RPD`), supervised process watchdogs (`STOP` sentinel, `<ID>-handoff.md`), and live full-stack E2E testing.
- **[05 — Tooling & Enablement (Managers & Squads)](docs/presentation/05-TOOLING-AND-ENABLEMENT.md)**: OpenCode CLI vs. GitHub Copilot Enterprise vs. GUI IDEs vs. M365 Copilot, plus the 5-step kata and `govtech-agentic-starter` setup guide.
- **[04-EVIDENCE-SHOWCASE — Visual & Video Evidence](docs/presentation/04-EVIDENCE-SHOWCASE.md)**: Curated Before/After UI progression, archived review packs, and captioned `.webm` walkthrough videos.
- **[05-FAILURE-CASE-STUDIES — 11 Engineering Post-Mortems](docs/presentation/05-FAILURE-CASE-STUDIES.md)**: Root causes and deterministic fixes for retry thrashing, parallel TPM crashes, mocked-test blind spots, hollow submissions, and process watchdogs.
- **[08 — Live Demo & Walkthrough Runbook](docs/presentation/08-LIVE-DEMO-SCRIPT.md)**: 10-minute live demo script with offline `.webm` fallback.
- **[09 — January 4 Interim R&D Checkpoint](docs/presentation/09-JAN-04-INTERIM-UPDATE.md)**: Mid-point leadership readout and week-two options.

## Quickstart (Local Development)
1. **Database & API (.NET 10 + SQL Server 2025)**:

       dotnet run --project src/Pricing.Api

2. **Frontend (Angular + GOV.UK Design System)**:

       cd src/client
       npm install
       npm start

3. **Verification & Quality Gates**:

       dotnet build GovTechEstimator.slnx --warnaserror
       dotnet test tests/Pricing.Tests/Pricing.Tests.csproj
       cd src/client && npm run lint && npm run test:e2e
       powershell -ExecutionPolicy Bypass -File "tests\harness.tests.ps1"
