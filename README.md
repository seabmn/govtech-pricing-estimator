# GovTech Commercial Pricing & Bid Estimator

An enterprise-grade UK Public Sector / GDS commercial pricing and bid assurance platform built with **.NET 10**, **SQL Server 2025**, **Angular**, and the official **GOV.UK Design System (`govuk-frontend`)**—engineered using an autonomous multi-agent workflow governed by human Product Owner sign-off.

## Executive & Engineering Presentation Suite (January 2027)
- **[00 — M365 Copilot Deck & Whitepaper Blueprint](docs/presentation/00-M365-COPILOT-DECK-OUTLINE.md)**: Ready-to-paste prompts and index for generating branded Civica `.pptx`/`.docx` deliverables.
- **[01 — Executive Brief](docs/presentation/01-EXECUTIVE-BRIEF.md)**: Scaling autonomous delivery within Civica's GitHub Enterprise Copilot, M365 grounding, and client-funded Azure OpenAI governance model.
- **[02 — The Engineering Learning Journey](docs/presentation/02-LEARNING-JOURNEY.md)**: Empirical lessons from local LLMs, 7-way parallel `TPM` collisions, prompt-to-governance evolution, and Hypothesis-Driven Debugging.
- **[03 — Architecture & Governance Guardrails](docs/presentation/03-ARCHITECTURE-AND-GOVERNANCE.md)**: Annotated guide to `AGENTS.md`, Clean Architecture (`NetArchTest`), static analyzers (`SonarAnalyzer`), and non-destructive EF Core migration gates.
- **[04 — Evidence & Visual Walkthrough Showcase](docs/presentation/04-EVIDENCE-SHOWCASE.md)**: Curated Before/After UI progression, archived review packs, and per-scenario Playwright walkthrough videos.
- **[05 — Engineering Failure Case Studies](docs/presentation/05-FAILURE-CASE-STUDIES.md)**: Deep dive into 11 real failure modes (retry thrashing, quota physics, green-test UI bugs, schema collisions, migration data safety, supervised child-process watchdogs) and how each was solved.
- **[06 — Agentic Tooling Evaluation](docs/presentation/06-AGENTIC-TOOLING-COMPARISON.md)**: Why OpenCode CLI was chosen, honest CLI vs. GUI trade-offs, and how it pairs with GitHub Enterprise Copilot and M365 Copilot.
- **[07 — Engineer Enablement Blueprint](docs/presentation/07-ENGINEER-ENABLEMENT-BLUEPRINT.md)**: Self-guided 5-step kata vs. cloning `govtech-agentic-starter`.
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
