# 00 — M365 Copilot Conversion Blueprint (Civica Branded `.pptx` / `.docx`)

## Suggested M365 Copilot Prompt (Run on Work PC with Civica Brand Template)
> "Using our Civica corporate presentation template, create a 10-slide executive & engineering briefing from `01-EXECUTIVE-BRIEF.md`, `02-LEARNING-JOURNEY.md`, `03-ARCHITECTURE-AND-GOVERNANCE.md`, `04-EVIDENCE-SHOWCASE.md`, and `05-FAILURE-CASE-STUDIES.md`. Keep slides visual and concise with speaker notes, highlighting how repository governance (`AGENTS.md`, Gherkin specs, `NetArchTest`, and non-destructive EF migration gates) enables safe delivery under GitHub Enterprise Copilot seats and client-funded Azure OpenAI tenants."

## Recommended 10-Slide Structure
- **Slide 1 — Title & Framing**: *Operationalizing Autonomous Coding Agents Safely for UK Public Sector Delivery* (Personal £0.00 R&D Spike → Civica Enterprise Playbook).
- **Slide 2 — Strategic Goal**: Positioning as a Governance & Reliability Force-Multiplier (offloading Gherkin backlog delivery & hardening rapid prototypes for production).
- **Slide 3 — Enterprise Tooling Fit**: Zero-extra-token baseline via **GitHub Enterprise Copilot** (`AGENTS.md` + `.github/copilot-instructions.md`) + **M365 Copilot** Gherkin authoring + client-funded **Azure OpenAI (UK South, ZDR)** bursts.
- **Slide 4 — Architecture Overview**: `.NET 10` Clean Architecture (`Domain` → `Application` → `Infrastructure` → `Api`), SQL Server 2025, Angular Signals, and `govuk-frontend`.
- **Slide 5 — Empirical Learning Journey**: Local LLMs → 7-way parallel `TPM` crash → sequential failover queue (`3.5-flash-lite` ↔ `3.1-flash-lite`).
- **Slide 6 — Prompt Engineering Evolution**: Moving from fragile mega-prompts to terse orchestration pointers backed by versioned `AGENTS.md` rules and executable Gherkin scenarios.
- **Slide 7 — Failure Case Study 1 (Debugging & Quality)**: Stopping agent thrashing via Hypothesis-Driven Debugging (`AB#1060`) & catching "Green Tests, Broken UI" (`AB#1048`, `AB#1067` / `UI-13`).
- **Slide 8 — Failure Case Study 2 (Production Data Safety)**: Blocking destructive EF Core migrations (`DropColumn`, `EnsureDeleted` in `AB#1069`) & enforcing Clean Architecture (`NetArchTest` in `AB#1068`).
- **Slide 9 — Evidence & Audit Trail**: Live walkthrough of `REVIEW_PACK.md` (Before/After PNGs, per-scenario Playwright `.webm` playlists, and clickable HTML coverage).
- **Slide 10 — Next Steps on January 11th**: Retrofitting these guardrails onto live internal tools & taking on well-scoped Gherkin stories.

## Living Sprint Metrics Ledger (Update as Batches Merge)
- **Foundation & Governance Merged on `master`**: `AB#1042`–`AB#1051`, `AB#1060`, `AB#1064` (SonarAnalyzer/ESLint), `AB#1067` (UI-13), `AB#1068` (NetArchTest), `AB#1069` (Migration Safety).
- **Personal Study API Spend**: **£0.00** (Synthetic data only; zero Civica or client IP).
