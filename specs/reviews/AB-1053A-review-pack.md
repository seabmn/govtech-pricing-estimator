# AB-1053A Review Pack — Commercial Engagement Model (T&M vs. Fixed Price) Backend & Persistence

## Gherkin Feature & Scenarios

### Feature: Commercial Engagement Model (Time & Materials vs. Fixed Price) (`AB-1053A`)
As a Bid Lead, I want estimates to support Commercial Engagement Models (Time & Materials vs. Fixed Price) and select risk factors (SC/DV Clearance, Legacy Integration, Hard Milestone Penalties) so that pricing calculations enforce domain invariants and persist correctly to SQL Server 2025.

### Scenario: Time & Materials model enforces contingency lock to 0.00% (Valid / 400 Exception)
**Given** the commercial model is set to Time & Materials (`CommercialModel.TimeAndMaterials`)
**When** contingency percent is configured to 0.00%
**Then** calculation succeeds and contingency amount is £0.00
**And** if non-zero contingency is provided, a DomainException with HTTP 400 ProblemDetails is returned.

### Scenario: Fixed Price model requires delivery risk contingency between 10.00% and 35.00% (Valid / 400 Exception)
**Given** the commercial model is set to Fixed Price (`CommercialModel.FixedPrice`)
**When** contingency percent is within 10.00% to 35.00% (e.g. 15.00%)
**Then** calculation succeeds and delivery risk contingency is correctly applied
**And** if contingency is outside 10.00% - 35.00% (e.g. 5.00% or 40.00%), a DomainException with HTTP 400 ProblemDetails is returned.

### Scenario: Estimate persistence and migration with CommercialModel and RiskFactors
**Given** an estimate is created or updated with selected CommercialModel and RiskFactors
**When** saved to SQL Server 2025 via EF Core using database `GovTechEstimator_AB1053A`
**Then** columns `Model` and `RiskFactors` are successfully stored and retrieved.

---

## Git Diff Statistics (`git diff --stat origin/epic/AB-1052-commercial-core`)
```text
 specs/reviews/AB-1053A-handoff.md                  | 63 ++++++++++++++++++++++
 src/Pricing.Api/Controllers/EstimatesController.cs |  4 +-
 src/Pricing.Api/appsettings.Development.json       |  2 +-
 src/Pricing.Api/appsettings.json                   |  2 +-
 src/Pricing.Application/CreateEstimateDto.cs       |  4 ++
 src/Pricing.Application/EstimateDataModel.cs       |  4 ++
 src/Pricing.Application/EstimateDto.cs             |  4 ++
 src/Pricing.Application/EstimateService.cs         | 22 ++++++--
 src/Pricing.Application/UpdateEstimateDto.cs       |  4 ++
 src/Pricing.Domain/CommercialModel.cs              |  7 +++
 src/Pricing.Domain/EstimateBreakdown.cs            |  8 ++-
 src/Pricing.Domain/PricingCalculator.cs            | 26 +++++++--
 src/Pricing.Domain/WorkstreamAllocation.cs         |  5 ++
 .../DesignTimeEstimatorDbContextFactory.cs         |  2 +-
 src/Pricing.Infrastructure/Estimate.cs             |  5 ++
 src/Pricing.Infrastructure/EstimatorDbContext.cs   |  7 ++-
 .../SqlEstimateRepository.cs                       |  6 +++
 tests/Pricing.Tests/MigrationSafetyTests.cs        | 16 +++---
 tests/Pricing.Tests/PricingPropertyTests.cs        | 43 ++++++++++++++++++++--
 19 files changed, 211 insertions(+), 25 deletions(-)
```

---

## Standards Audit
- **NET-01 (Financial Precision):** All currency amounts, day rates, and percentages utilize `decimal` types and are rounded using `MidpointRounding.AwayFromZero`.
- **NET-02 (Clean Architecture Boundaries):** Domain projects remain free of persistence and HTTP references; Application depends only on Domain.
- **NET-03 (C# Conventions):** File-scoped namespaces, PascalCase public members, and nullable reference types adhered to.
- **NET-04 (Persistence & Security):** EF Core decimal columns specify `[Precision(18, 2)]`. Parameterized queries and isolated `GovTechEstimator_AB1053A` database used throughout.
- **NET-05 (Verification Gate):** Passes `dotnet build --warnaserror` (0 warnings, 0 errors) and all 34 unit/integration/property tests (`Pricing.Tests`).

---

## Change & Deletion Rationale
- Added `CommercialModel` enum (`TimeAndMaterials`, `FixedPrice`) and risk factors support to Domain, Application DTOs/Service, and Infrastructure `Estimate` entity.
- Implemented EF Core migration (`AddCommercialModelToEstimate`) and verified migration safety tests and database persistence against `GovTechEstimator_AB1053A`.
- Added property and unit tests verifying domain invariants for T&M and Fixed Price contingency rules.

---

## Human Sign-Off
- [ ] Product Owner Sign-Off: ____________________ Date: _________
- [ ] Technical Lead Sign-Off: ____________________ Date: _________
- [ ] QA / Compliance Sign-Off: ____________________ Date: _________
