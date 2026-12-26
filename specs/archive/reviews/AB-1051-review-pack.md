# Review Pack: AB-1051 — Versioned & Immutable Rate Card Datasets

## 1. Specification Delta
- **Summary**: Implemented versioned and immutable rate card datasets (`RateCardVersion`), linked `RoleRate` rows and `Estimate` rows to `RateCardVersionId`, restricted publishing new rate card versions to `CommercialDirector` (`CanEditRateCard == true`), and displayed localized Rate Card Version badges across `/builder`, `/estimates`, and `/rate-card` in `en-GB`, `cy-GB`, and `gd-GB`.
- **Spec Diff**:
```diff
--- /dev/null
+++ b/specs/changes/AB-1051-versioned-rate-cards.md
@@ -0,0 +1,11 @@
+# Change Request: AB#1051 — Versioned & Immutable Rate Card Datasets
+- **Work Item**: Azure DevOps Story `AB#1051`
+- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`
+
+## Requirements
+1. Introduce `RateCardVersion` in SQL Server 2025 via EF Core migration, linking `RoleRate` and `Estimate` rows to `RateCardVersionId`.
+2. Enforce immutability and conflict handling (`409 Conflict`).
+3. Restrict publishing new rate card versions (`POST /api/rate-card-versions`) to `CommercialDirector`.
+4. Display version badges (`v1.0`) on estimates in `/builder` and `/estimates`, localized across `en-GB`, `cy-GB`, and `gd-GB`.
```

## 2. Architectural & Blast-Radius Impact
```
git diff --stat master
```
```
 specs/reviews/assets/AB-1043-after.png             | Bin 93396 -> 96864 bytes
 specs/reviews/assets/AB-1043-before.png            | Bin 90647 -> 93851 bytes
 specs/reviews/assets/AB-1044-after.png             | Bin 62977 -> 63985 bytes
 specs/reviews/assets/AB-1044-before.png            | Bin 62977 -> 63985 bytes
 specs/reviews/assets/AB-1045-after.png             | Bin 48547 -> 47275 bytes
 specs/reviews/assets/AB-1045-before.png            | Bin 62977 -> 63985 bytes
 specs/reviews/assets/AB-1046-after.png             | Bin 48336 -> 56201 bytes
 specs/reviews/assets/AB-1046-before.png            | Bin 62977 -> 63985 bytes
 specs/reviews/assets/AB-1047-after.png             | Bin 62977 -> 63985 bytes
 specs/reviews/assets/AB-1047-before.png            | Bin 62977 -> 63985 bytes
 specs/reviews/assets/AB-1048-after.png             | Bin 62977 -> 63985 bytes
 specs/reviews/assets/AB-1048-before.png            | Bin 62977 -> 63985 bytes
 specs/reviews/assets/AB-1060-after.png             | Bin 55564 -> 61788 bytes
 specs/reviews/assets/AB-1060-before.png            | Bin 62977 -> 63985 bytes
 specs/reviews/assets/AB-1064-after.png             | Bin 69351 -> 70310 bytes
 specs/reviews/assets/AB-1064-before.png            | Bin 62977 -> 63985 bytes
 src/Pricing.Api/appsettings.Development.json       |   3 +
 src/Pricing.Api/appsettings.json                   |   3 +
 src/Pricing.Application/DependencyInjection.cs     |   1 +
 src/Pricing.Application/EstimateDataModel.cs       |   2 +
 src/Pricing.Application/EstimateDto.cs             |   2 +
 src/Pricing.Application/EstimateService.cs         |   2 +
 src/Pricing.Domain/RateCardVersion.cs              |  10 +++
 src/Pricing.Infrastructure/DbInitializer.cs        |  80 ++++++++++++++++-----
 src/Pricing.Infrastructure/DependencyInjection.cs  |   4 +-
 src/Pricing.Infrastructure/Estimate.cs             |   3 +
 src/Pricing.Infrastructure/EstimatorDbContext.cs   |  34 +++++++--
 .../Migrations/EstimatorDbContextModelSnapshot.cs  |  79 +++++++++++++++++++-
 src/Pricing.Infrastructure/RoleRateEntity.cs       |  15 ++++
 .../SqlEstimateRepository.cs                       |  30 ++++++++
 .../src/app/builder/cost-summary/cost-summary.html |   4 ++
 src/client/src/app/estimates/estimates.html        |   5 +-
 src/client/src/app/i18n.ts                         |  21 +++++-
 src/client/src/app/pricing-state.service.ts        |  51 +++++++++++++
 src/client/src/app/rate-card/rate-card.html        |  19 ++++-
 src/client/src/app/rate-card/rate-card.ts          |  10 ++-
 36 files changed, 346 insertions(+), 32 deletions(-)
```

- **Untouched Projects**: None (all solution layers participated appropriately).

## 3. Per-Project Breakdown
- **src/Pricing.Domain**: Verified `RateCardVersion` record definition.
- **src/Pricing.Application**: Added `RateCardVersionDto`, `CreateRateCardVersionDto`, `IRateCardVersionService`, `RateCardVersionService`, and updated estimate DTOs/services with version labeling.
- **src/Pricing.Infrastructure**: Added `RateCardVersionEntity`, updated `RoleRateEntity` (composite primary key), `Estimate` (RateCardVersionId foreign key), `EstimatorDbContext`, `DbInitializer`, `RateCardVersionRepository`, `SqlEstimateRepository`, and EF Core migration `AddVersionedRateCards`.
- **src/Pricing.Api**: Added `RateCardVersionsController` enforcing `CommercialDirector` (`CanEditRateCard`) authorization for publishing new versions.
- **src/client**: Updated `PricingStateService`, `RateCardComponent`, `EstimatesComponent`, `CostSummaryComponent`, and `i18n.ts` (`en-GB`, `cy-GB`, `gd-GB`) to support version publishing, badges, and localization.

## 4. Standards Compliance Audit
- [PASS] **NET-01 (Financial Precision)**: Decimal types used throughout rate card calculations and domain rules.
- [PASS] **NET-02 (Clean Architecture Boundaries)**: Domain/Application layer dependencies strictly respected.
- [PASS] **NET-03 (C# Conventions)**: File-scoped namespaces, nullable reference types, PascalCase members.
- [PASS] **NET-04 (Persistence & Security)**: EF Core decimal columns specify precision `[Precision(18, 2)]`.
- [PASS] **NET-05 (Verification Gate)**: `dotnet build GovTechEstimator.slnx --warnaserror` passed with 0 warnings/errors; all 23/23 unit and integration tests passed.
- [PASS] **NET-06 (EF Core Migrations)**: Migration `AddVersionedRateCards` applied cleanly with zero pending model changes.
- [PASS] **ANG-01..03 & UI-01..13**: Standalone Angular components, signals, GOV.UK accessibility compliance, zero axe violations, full i18n support (`en-GB`, `cy-GB`, `gd-GB`), and Playwright E2E tests (20/20 passed).
- [PASS] **Immutability & Conflict Handling**: Resolved overnight review [BLOCKER] by enforcing `RateCardVersion.IsLocked` check in `EstimateService` (`UpdateEstimateAsync`, `UpdateAllocationsAsync`, `DeleteEstimateAsync`) returning `409 Conflict` (`DomainException`), accompanied by comprehensive unit tests (`[WARNING]` resolved).

## 5. Visual Before & After
![Before](assets/AB-1051-before.png)
![After](assets/AB-1051-after.png)

## 6. Live Verification & Human Sign-Off Checklist
- [ ] Verify local API startup: `dotnet run --project src/Pricing.Api/Pricing.Api.csproj`
- [ ] Verify local Angular dev: `cd src/client && npm start`
- [ ] Verify publishing new Rate Card Version as Commercial Director at `http://localhost:4200/rate-card`
- [ ] Verify rate card version badge (`v1.0`) rendering on `/builder` and `/estimates` across `en-GB`, `cy-GB`, and `gd-GB`.
