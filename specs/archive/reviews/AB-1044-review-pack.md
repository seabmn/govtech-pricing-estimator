# Review Pack: AB#1044 — SQL Server Seeded Reference Data & REST Lookup Endpoints

## 1. Specification Delta
- **Summary**: Implemented SQL Server 2025 persistence and idempotent startup seeding for `RoleRates` (`Junior Dev` £450, `Senior Dev` £650, `Principal Architect` £850, `Delivery Lead` £750) and `Workstreams` (`Discovery`, `Alpha`, `Beta`, `Live` with sort order) plus 2 realistic sample GovTech estimates. Exposed `GET /api/roles` and `GET /api/workstreams` REST endpoints, and removed all hardcoded role/workstream lookup arrays from the Angular SPA (`UI-10`), replacing them with reactive `HttpClient` fetching.
- **`git diff specs/`**:
```diff
diff --git a/specs/requirements.md b/specs/requirements.md
index f2ea4fb..17f3b0f 100644
--- a/specs/requirements.md
+++ b/specs/requirements.md
@@ -26,6 +26,12 @@
 - **Touch-Friendly Role Assignment**: Provide an accessible mobile/touch assignment flow (selecting a target workstream and tapping `+ Add` on any role card, plus moving or removing rows) without relying on pointer drag-and-drop, while keeping drag-and-drop active on desktop (`>= 768px`).
 - **Localized Controls**: All mobile controls, workstream selectors, and action buttons support `en-GB`, `cy-GB`, and `gd-GB`.
 
+### SQL Server Seeded Reference Data & REST Lookup Endpoints (AB#1044)
+- **Persisted Lookup Entities (`UI-10`)**: `RoleRateEntity` (Junior Dev £450, Senior Dev £650, Principal Architect £850, Delivery Lead £750) and `WorkstreamEntity` (Discovery, Alpha, Beta, Live with sort order) persisted in SQL Server 2025 via EF Core entities and migrations.
+- **Idempotent Startup Seeding**: Database seeder automatically applies migrations and seeds lookup reference data plus 2 realistic sample GovTech estimates if `Estimates` table is empty.
+- **REST Endpoints (`Pricing.Api`)**: Exposes `GET /api/roles` and `GET /api/workstreams` from SQL Server.
+- **Zero Hardcoded Frontend Lookups**: Angular SPA fetches roles and workstreams via `HttpClient` (`GET /api/roles`, `GET /api/workstreams`), eliminating hardcoded lookup arrays.
+
 ### Resolved Decisions
 1. Discount application order (contingency vs discount): Contingency is applied to Subtotal FIRST, and Discount is applied to (Subtotal + Contingency) SECOND, before UK VAT (20%).
 
```

## 2. Architectural & Blast-Radius Impact
- **`git diff --stat`**:
```
 specs/requirements.md                              |  6 ++++
 src/Pricing.Api/Controllers/RolesController.cs     | 26 +++++++++++++++-
 src/Pricing.Api/Controllers/WorkstreamsController.cs | 34 ++++++++++++++++++++++
 src/Pricing.Api/Program.cs                         |  7 +++++
 src/Pricing.Infrastructure/DbInitializer.cs        | 84 +++++++++++++++++++++++++++++++++++++++++++++++++++
 src/Pricing.Infrastructure/EstimatorDbContext.cs   | 15 +++++++++
 .../Migrations/20261225161111_AddLookupsAndSeed.cs | 31 +++++++++++++++++++
 .../Migrations/EstimatorDbContextModelSnapshot.cs  | 36 ++++++++++++++++++++++
 src/Pricing.Infrastructure/RoleRateEntity.cs       |  6 ++++
 src/Pricing.Infrastructure/WorkstreamEntity.cs     |  7 +++++
 src/client/e2e/estimator.spec.ts                   | 31 +++++++++++++++++++
 src/client/src/app/app.html                        | 18 +++++------
 src/client/src/app/app.ts                          | 20 ++++++++++--
 tests/Pricing.Tests/EstimateServiceTests.cs        | 15 +++++++++
 14 files changed, 318 insertions(+), 13 deletions(-)
```
- **Untouched Projects**: `Pricing.Domain`, `Pricing.Application`.

## 3. Per-Project Breakdown
- **`Pricing.Infrastructure`**:
  - Added `RoleRateEntity` and `WorkstreamEntity`.
  - Updated `EstimatorDbContext` with `RoleRates` and `Workstreams` DbSets and precision configurations.
  - Added `DbInitializer` for automated EF Core migration application, idempotent lookup seeding, and sample estimate seeding.
  - Added EF Core migration `AddLookupsAndSeed`.
- **`Pricing.Api`**:
  - Updated `RolesController` (`GET /api/roles`) to query SQL Server with fallback to domain constants.
  - Added `WorkstreamsController` (`GET /api/workstreams`) querying SQL Server with fallback.
  - Integrated `DbInitializer` into `Program.cs` startup pipeline.
- **`Pricing.Tests`**:
  - Added integration test `GetWorkstreams_ReturnsWorkstreamsList` verifying `GET /api/workstreams`.
- **`src/client`**:
  - Refactored `App` component (`app.ts`, `app.html`) to fetch roles (`GET /api/roles`) and workstreams (`GET /api/workstreams`) via `HttpClient`, removing hardcoded lookup arrays.
  - Added Playwright E2E tests and captured before/after visual verification screenshots.

## 4. Standards Compliance Audit
- **NET-01 (Financial Precision)**: [PASS] All day rates and currency values use `decimal` with explicit precision (`HasPrecision(18, 2)`).
- **NET-02 (Clean Architecture Boundaries)**: [PASS] Domain and application layers remain completely pure and decoupled from infrastructure persistence details.
- **NET-03 (C# Conventions)**: [PASS] File-scoped namespaces, PascalCase naming conventions, and nullable reference types adhered to.
- **NET-04 (Persistence & Security)**: [PASS] Parameterized EF Core LINQ queries and robust error handling/fallbacks implemented.
- **NET-05 (Verification Gate)**: [PASS] `dotnet build GovTechEstimator.slnx --warnaserror` (0 warnings) and all xUnit tests passed successfully.
- **ANG-01 (Modern Angular)**: [PASS] Standalone components, `inject()`, reactive signals, and strict TypeScript used.
- **ANG-02 (Reactive Accuracy)**: [PASS] Role palette and workstream columns update reactively upon API load.
- **ANG-03 (Component Granularity)**: [PASS] Clear separation between HTTP service communication and UI display.
- **UI-01..04 (GOV.UK & Accessibility)**: [PASS] High contrast surfaces, explicit form labels, and keyboard accessibility maintained.
- **UI-05 (Automated Accessibility & E2E Gate)**: [PASS] Zero `@axe-core/playwright` violations across all checks.
- **UI-10 (Zero Hardcoded Lookup Data)**: [PASS] All role day-rates and workstream columns are fetched from SQL Server via REST API (`GET /api/roles`, `GET /api/workstreams`).

## 5. Visual Before & After
- **Before**: `![Before (AB-1044)](assets/AB-1044-before.png)`
- **After**: `![After (AB-1044)](assets/AB-1044-after.png)`

## 6. Live Verification & Human Sign-Off Checklist
- **How to Test Locally**:
  1. Start API: `cd src/Pricing.Api && dotnet run`
  2. Start Angular Client: `cd src/client && npm start`
  3. Run .NET Tests: `dotnet test tests/Pricing.Tests/Pricing.Tests.csproj`
  4. Run E2E Tests: `cd src/client && npm run test:e2e`
- **Sign-Off Checkboxes**:
  - [ ] Verify SQL Server `GET /api/roles` returns seeded day rates.
  - [ ] Verify SQL Server `GET /api/workstreams` returns Discovery, Alpha, Beta, Live.
  - [ ] Verify database seeder initializes lookup data and 2 sample GovTech estimates idempotently on startup.
  - [ ] Verify Angular client successfully fetches roles and workstreams via `HttpClient` with zero hardcoded arrays.
  - [ ] Verify zero accessibility violations via Playwright axe-core.
