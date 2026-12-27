# 03 — Architecture & Governance Guardrails (Annotated Guide)

> **Design Note**: To avoid inflating per-turn LLM input tokens (`TPM`), `AGENTS.md` and `.opencode/standards/*.md` are kept intentionally terse. This document provides the human commentary explaining *why* each guardrail exists.

## 1. Layered Clean Architecture & Automated Enforcement (`AB#1068`)
- **`Pricing.Domain`**: Pure C# records, invariants, and `PricingCalculator` (`decimal` financial math, `MidpointRounding.AwayFromZero`). Zero framework dependencies.
- **`Pricing.Application`**: Use-case orchestration, DTOs, and repository interfaces.
- **`Pricing.Infrastructure`**: EF Core 10 + SQL Server 2025 persistence, migrations, and idempotent seeding.
- **`Pricing.Api`**: Thin controllers, `X-Active-Persona` RBAC enforcement, and RFC 7807 `ProblemDetails`.
- **Automated Gate**: `NetArchTest.Rules` (`ArchitectureTests.cs`) fails `dotnet test` immediately if any agent introduces an illegal layer dependency or forgets an EF migration (`HasPendingModelChanges()`).

## 2. Zero-Server Static Quality Gates (`AB#1064`)
- **`SonarAnalyzer.CSharp` + `TreatWarningsAsErrors`**: Enforces SonarQube C# complexity, null-safety, and security rules inside every `dotnet build` with zero background server overhead.
- **`angular-eslint` + `eslint-plugin-sonarjs`**: Enforces TypeScript/HTML complexity and accessibility rules inside `npm run lint`.

## 3. Production Data-Safety Migration Guardrails (`AB#1069`)
- **Why**: Autonomous agents resolving schema conflicts can accidentally generate `DropColumn`, `DropTable`, or `EnsureDeleted()`, which would destroy live production data on deployment.
- **Enforcement**: `MigrationSafetyTests.cs` scans all migrations after initial release and fails the build unless destructive operations carry an explicit `[AllowDestructiveMigration]` justification, while `Database:AutoMigrateOnStartup` is disabled in Production in favour of idempotent CI/CD SQL scripts.

## 4. Scaling & Visual Verification Guardrails (`ANG-07`, `UI-13`, `UI-14`)
- **`ANG-07` (Feature-Scoped E2E Files)**: Each story writes `e2e/ab-XXXX-<feature>.spec.ts` instead of bloating a monolithic spec file.
- **`UI-13` (Visible GDS Labels)**: Prevents agents from using `aria-label` alone on inputs.
- **`UI-14` (Per-Scenario Video Playlists)**: Playwright records `.webm` clips for new Gherkin scenarios (`video: 'on'`) and retains failure videos (`retain-on-failure`) at zero LLM token cost.
