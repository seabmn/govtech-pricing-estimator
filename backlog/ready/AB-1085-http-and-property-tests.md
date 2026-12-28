# AB#1085 — Full-Stack HTTP Integration Tests (WebApplicationFactory) & Financial Property Tests (FsCheck)
- **Priority**: P2 | **Sponsor**: Principal Architect & QA Lead | **Status**: Ready
- **Scope**: `tests/Pricing.Tests` (`Pricing.Tests.csproj`, `ApiIntegrationTests.cs`, `PricingPropertyTests.cs`)

## Behavioral Gherkin Scenarios

    Feature: Full-Stack HTTP Pipeline and Randomized Financial Property Verification

      Scenario: WebApplicationFactory verifies real HTTP routing, persona RBAC, and ProblemDetails
        Given an in-process TestServer via WebApplicationFactory<Program> backed by SQL Server 2025
        When a "BidViewer" sends POST "/api/estimates" over HTTP
        Then the HTTP pipeline returns status 403 Forbidden with Content-Type "application/problem+json"
        And when a "CommercialDirector" sends POST "/api/estimates" over HTTP
        Then the HTTP pipeline returns status 201 Created and persists the record in SQL Server

      Scenario: FsCheck proves financial rounding invariants across 100 randomized estimate inputs
        Given 100 randomized combinations of Days (0..500), DayRates (£100..£2500), Contingency (0..35%), and Discount (0..25%)
        When PricingCalculator computes EstimateBreakdown for every generated input
        Then GrossTotal always equals NetTotal + VatAmount to exact 2-decimal GBP precision
## CI/CD Database Portability & Seed Requirements
1. **Idempotent Reference Seeding**: `WebApplicationFactory<Program>` test fixtures must invoke `DbInitializer` so SFIA Roles, Workstreams, Personas, and Rate Card `v1.0` are deterministically seeded before tests run, while each write test creates isolated data (`Guid`) so tests are order-independent.
2. **Zero-Config Local + CI Execution**: Support SQL Server 2025 locally when `ConnectionStrings:DefaultConnection` is reachable, and automatically fall back to relational **SQLite In-Memory** (`Microsoft.EntityFrameworkCore.Sqlite`, keeping open a shared `SqliteConnection` per fixture—never EF `UseInMemoryDatabase`) when running on GitHub Actions or Azure DevOps hosted agents without SQL Server.

## First-Pass Verification Artifacts (AB-1085)
- **E2E Spec**: `src/client/e2e/ab-1085-walkthrough.spec.ts` (run via `npx playwright test e2e/ab-1085-walkthrough.spec.ts` only; include `data-testid="e2e-caption"` step overlays with 800ms holds).
- **Screenshots**: `specs/reviews/assets/AB-1085-before.png` and `specs/reviews/assets/AB-1085-after.png`.
- **Video**: `specs/reviews/videos/ab-1085.webm` (single self-contained walkthrough video for AB-1085 only).
- **Review Pack**: `specs/reviews/AB-1085-review-pack.md` containing `git diff --stat master`, 3-Outcome test proof, and working relative links to all 3 media artifacts.
