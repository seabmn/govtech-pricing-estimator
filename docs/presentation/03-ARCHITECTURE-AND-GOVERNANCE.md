# 03 — Architecture & Governance Guardrails (Annotated Guide)

> **Token Efficiency Design**: `AGENTS.md`, `.github/copilot-instructions.md`, and `.opencode/standards/*.md` are kept intentionally terse because AI coding agents re-read them on every tool turn. This guide provides the human commentary explaining *why* each control exists and how it maps to enterprise governance.

## 1. Clean Architecture & Automated Boundary Enforcement (`AB#1068`)

    [ Angular SPA + govuk-frontend ]  (Signals, Trilingual i18n, X-Active-Persona)
                   |  HTTPS / JSON + RFC 7807 ProblemDetails
                   v
    [ Pricing.Api ]                   (Thin Controllers, RBAC Policies, OpenTelemetry)
                   |
                   v
    [ Pricing.Application ]           (Use-Case Services, DTOs, Repository Interfaces)
                   |
                   +-----------------------------+
                   v                             v
    [ Pricing.Domain ]                [ Pricing.Infrastructure ]
    (Pure C# Records,                 (EF Core 10, SQL Server 2025,
     PricingCalculator,                Migrations, RateCardVersions,
     DomainExceptions)                 Idempotent DbInitializer)

- **Automated Architecture Gate (`tests/Pricing.Tests/ArchitectureTests.cs`)**: Uses `NetArchTest.Rules` to fail `dotnet test` immediately if `Pricing.Domain` references any external framework, if `Pricing.Api` touches `DbContext` directly, or if `EstimatorDbContext` has unmigrated schema changes (`HasPendingModelChanges()`).

## 2. Production Data-Safety & Multi-Branch Isolation (`AB#1069`)
- **Non-Destructive Migration Gate (`tests/Pricing.Tests/MigrationSafetyTests.cs`)**: Scans every EF Core migration created after `InitialCreate` and fails `dotnet test` if `DropTable`, `DropColumn`, `TRUNCATE`, or `DELETE FROM` appears without an explicit `[AllowDestructiveMigration]` justification comment.
- **No `EnsureDeleted()` in Production Code**: Automated test fails if `EnsureDeleted(` appears anywhere in `Pricing.Infrastructure` or `Pricing.Api`.
- **Safe Production Startup**: `Database:AutoMigrateOnStartup` is `true` in `appsettings.Development.json` and `false` in `appsettings.json` (where Azure DevOps release pipelines apply idempotent SQL scripts).
- **Worktree & Database Isolation**: Each branch runs against its own `GovTechEstimator_ABXXXX` database, cleaned up via `scripts/cleanup-merged.ps1` and `scripts/reset-dev-db.ps1`.

## 3. Zero-Server Static Analysis & Quality Gates (`AB#1064`)
- **Backend**: `SonarAnalyzer.CSharp` enforced via `<TreatWarningsAsErrors>true</TreatWarningsAsErrors>` in `Directory.Build.props`.
- **Frontend**: `angular-eslint` + `eslint-plugin-sonarjs` enforced via `npm run lint`.

## 4. Enterprise Tooling Portability (GitHub Copilot Enterprise + M365 + Azure OpenAI)
- **Zero-Extra-Token Baseline**: `.github/copilot-instructions.md` and `AGENTS.md` work out-of-the-box inside Civica's existing **GitHub Enterprise Copilot** seats with zero external API token spend.
- **M365 Copilot Grounding**: Product Owners author Gherkin scenarios grounded in SharePoint bid policies and brand guidelines, then drop them into `backlog/ready/`.
- **Client-Funded Burst Scale**: Where a client project funds Azure OpenAI / Microsoft Foundry tokens (UK South, Private Link, Zero Data Retention), the sequential worktree orchestrator scales delivery unattended.
## 5. Governing AI Agents Inside a 31,800-Test Enterprise Estate
Large public-sector `.NET` estates already maintain a disciplined three-tier test pyramid:
1. **Strict Unit Tests (~9,500 tests, ~4.5m)**: Single-method isolation (`1` focused assertion per test, mocking repository dependencies via `Moq`) verifying pure domain math and service branching.
2. **Zero-Mock Real-Database API Specifications (~21,000 tests, ~25m)**: Exhaustive route + HTTP verb + RBAC tests running against a clean, pre-seeded relational database with zero mocks.
3. **Browser E2E Scenarios (~1,300 Cucumber scenarios, ~7h overnight)**: Full UI journeys.

Introducing AI coding agents into that environment fails unless the agent is forced to respect all three tiers:
- **Mock Only in Unit Tests, Never in API/E2E Specs (`ANG-09` & `AB#1085`)**: Agents are barred from mocking `/api/**` in Playwright or faking `DbContext` in API integration tests (which hid the `409 Conflict` bug against the seeded `v1.0` rate card in `AB#1088`), enforcing the **zero-mock, pre-seeded real database** standard via `WebApplicationFactory<Program>`.
- **Protecting the Slow Browser Tier (`ANG-07`)**: Exhaustive route/verb/RBAC permutations belong in fast `.NET` API specifications, keeping browser Playwright specs thin, independent, and parallel so the overnight E2E tier does not balloon.
- **1-Second Pre-CI Guardrails (`AB#1068`, `AB#1069`)**: `NetArchTest.Rules` and `MigrationSafetyTests.cs` catch layer violations and destructive DDL (`DropColumn`/`EnsureDeleted`) in 1 second before a 30-minute CI pipeline ever starts.
- **UX Wireframes & Defect Screenshots**: Pre-sync materializes authenticated ADO attachments and GitHub Enterprise issue screenshots locally into `backlog/assets/<ID>/` so multimodal agents can inspect visual defects and mockups directly via local file reads.
