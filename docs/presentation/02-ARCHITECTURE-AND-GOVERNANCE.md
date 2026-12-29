# 02 — Architecture & Governance Guardrails (Principal Architect & Assurance View)

> **Audience**: Principal Architects, Enterprise Architects, Information Security / NCSC Assurance Leads, and QA Leads  
> **Design Principle**: Keep `AGENTS.md` and `.opencode/standards/*.md` ruthlessly terse (~60 lines) to minimize per-turn input token (`TPM`) burn, while enforcing every architectural and data-safety rule programmatically in `< 1 second` during build and test execution.

---

## 1. Why a Deterministic Harness Must Govern Probabilistic Models
A purely autonomous loop ("let the LLM decide when the story is finished") fails predictably under finite quotas and complex brownfield codebases:
1. **Hollow Implementations (`AB#1063`)**: An agent wrote a passing Playwright test and a green review pack without modifying a single `.cs` or `.ts` production file. **Control**: `Test-WorktreeGates` inspects `git diff --name-only master -- src/` and fails closed (`Hollow implementation`) if no production code changed.
2. **Self-Certified Blockers (`AB#1052`)**: An agent wrote `[BLOCKER] Tests are failing` inside `REVIEW_PACK.md` yet reported completion. **Control**: Deterministic exit-code verification (`dotnet build --warnaserror`, `dotnet test`, `npm run lint`, `ng build`) plus regex rejection of `[BLOCKER]` markers.
3. **Unreviewed Merges**: **Control**: `scripts/merge-branch.ps1` refuses to merge any branch until a human Product Owner has watched the `.webm` walkthrough video and ticked every checkbox (`- [x]`) in `specs/reviews/<ID>-review-pack.md`.

---

## 2. Clean Architecture & Automated Boundary Enforcement (`AB#1068`)

    [ Angular SPA + govuk-frontend ]  (Standalone Components, Signals, Trilingual i18n, X-Active-Persona)
                   |  HTTPS / JSON + RFC 7807 ProblemDetails + Configurable Timeout Interceptor
                   v
    [ Pricing.Api ]                   (Thin Controllers, RBAC Policies, Rate Limiter, OpenTelemetry)
                   |
                   v
    [ Pricing.Application ]           (Use-Case Services, DTOs, Repository Interfaces)
                   |
                   +-----------------------------+
                   v                             v
    [ Pricing.Domain ]                [ Pricing.Infrastructure ]
    (Pure C# Records,                 (EF Core 10, SQL Server 2025,
     PricingCalculator,                Migrations, AuditInterceptor,
     DomainExceptions)                 Idempotent DbInitializer)

- **Automated Dependency Rules (`tests/Pricing.Tests/ArchitectureTests.cs`)**: Uses `NetArchTest.Rules` to fail `dotnet test` in `< 500 ms` if `Pricing.Domain` references external packages, if `Pricing.Api` touches `EstimatorDbContext` directly, if public async methods omit `CancellationToken`, or if `EstimatorDbContext` has unmigrated schema changes (`HasPendingModelChanges()`).

---

## 3. Production Data-Safety, Auditability & Multi-Branch Isolation (`AB#1061`, `AB#1069`)
- **Non-Destructive Migration Gate (`tests/Pricing.Tests/MigrationSafetyTests.cs`)**: Scans every EF Core migration created after `InitialMigration` and fails `dotnet test` if `DropTable(`, `DropColumn(`, `TRUNCATE`, or `DELETE FROM` appears without an explicit `// [AllowDestructiveMigration]` justification comment.
- **Zero `EnsureDeleted()` in Production Assemblies**: Automated test scans `Pricing.Infrastructure` and `Pricing.Api` to guarantee `EnsureDeleted(` is never compiled into runtime code.
- **Safe Production Startup**: `Database:AutoMigrateOnStartup` is `true` in `appsettings.Development.json` and `false` in `appsettings.json` (where Azure DevOps / GitHub Actions release pipelines apply idempotent SQL scripts).
- **Transactional Audit Ledger (`AB#1061`)**: `AuditInterceptor` (`SaveChangesInterceptor`) records `Created`, `Update`, and `Deleted` events (`ActorPersona`, `BeforeGrossTotal`, `AfterGrossTotal`, `CorrelationId`, `TimestampUtc`) inside the exact same SQL Server transaction as the estimate mutation.
- **Ephemeral Branch Isolation**: Every worktree (`E:\dev\worktrees\AB-XXXX`) runs against its own SQL Server database (`GovTechEstimator_ABXXXX`) and isolated `API_PORT` / `E2E_PORT`, cleaned up via `scripts/cleanup-merged.ps1`.

---

## 4. Governing AI Agents Inside a 31,800-Test Enterprise Estate
Large UK public-sector `.NET` delivery programmes already operate a disciplined three-tier test pyramid:
1. **Strict Unit Tests (~9,500 tests, ~4.5m)**: Single-method isolation (`1` focused assertion per test, mocking repository dependencies via `Moq`) verifying pure domain math (`MidpointRounding.AwayFromZero`) and service branching.
2. **Zero-Mock Real-Database API Specifications (~21,000 tests, ~25m)**: Exhaustive route + HTTP verb + RBAC tests running against a clean, pre-seeded relational database with zero mocks.
3. **Browser E2E Scenarios (~1,300 Cucumber scenarios, ~7h overnight)**: Full end-to-end UI journeys.

Introducing AI agents into that estate succeeds only when the harness enforces all three tiers:
- **Mock Only in Unit Tests, Never in API/E2E Specs (`ANG-05` & `AB#1085`)**: Happy-path `page.route()` mocks in Playwright hid a real `HTTP 409 Conflict` bug (`AB#1088`) when re-saving Draft estimates linked to locked rate card `v1.0`. Agents must test Valid and Empty outcomes against the real `.NET` API and SQL Server database, mocking only `403`/`500` error states.
- **Keep the Browser Tier Thin (`ANG-04`)**: Exhaustive HTTP status/RBAC permutations belong in fast `.NET` `WebApplicationFactory` real-DB integration tests, keeping Playwright walkthroughs focused, independent, and parallelizable.
