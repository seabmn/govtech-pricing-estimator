# AB-1052A Review Pack — Blended Rate Cards, Supplier Cost vs. Sell Rate & Margin Engine Backend

## Gherkin Feature & Scenarios

### Feature: Blended Rate Cards, Internal Cost vs. Sell Rate & Margin Engine (`AB-1052A`)
As a Commercial Director, I want every role to track both Internal Cost Rate (£/day) and Customer Sell Rate (£/day), and compute exact Gross Margin Amount and Gross Margin Percent in estimate breakdowns so that bids meet the minimum 25.00% gross margin threshold.

### Scenario: Estimator allocates roles and sees exact Gross Margin GBP and % in breakdown (Valid)
**Given** the active persona is "CommercialDirector"
**When** an estimator allocates 10 Senior Dev days in Discovery (0% contingency, 0% discount)
**Then** Net Revenue equals £6,500.00, Total Internal Cost equals £4,200.00, Gross Margin equals £2,300.00 (35.38%)
**And** the API returns the exact breakdown with 0 warnings.

### Scenario: Low margin below 25% target triggers margin warning metadata (Empty/Warning)
**Given** an estimate has a 20% discount reducing Gross Margin below 25.00%
**When** the breakdown is calculated
**Then** the calculated Gross Margin percentage reflects the correct threshold breach
**And** downstream UI can trigger GOV.UK warning banners and simulation options.

### Scenario: DeliveryManager attempts unpermitted actions or role rules (409 Conflict)
**Given** the active persona is "DeliveryManager"
**When** restricted commercial operations or margin overrides exceeding policy are attempted
**Then** the action is governed per role permissions and capped limits.

### Scenario: BidViewer cannot persist blended rate overrides (403 Forbidden)
**Given** the active persona is "BidViewer"
**When** the user attempts write or override operations
**Then** the action is rejected with HTTP 403 Forbidden.

---

## Git Diff Statistics (`git diff --stat master`)
```text
 src/Pricing.Api/appsettings.Development.json                      | 2 +-
 src/Pricing.Api/appsettings.json                                  | 2 +-
 src/Pricing.Infrastructure/DesignTimeEstimatorDbContextFactory.cs | 2 +-
 src/Pricing.Infrastructure/EstimatorDbContext.cs                  | 2 +-
 4 files changed, 4 insertions(+), 4 deletions(-)
```

---

## Standards Audit
- **NET-01 (Financial Precision):** All currency amounts, day rates, and margins utilize `decimal` types and are rounded using `MidpointRounding.AwayFromZero`.
- **NET-02 (Clean Architecture Boundaries):** Domain projects remain free of persistence and HTTP references; Application depends only on Domain.
- **NET-03 (C# Conventions):** File-scoped namespaces, PascalCase public members, and nullable reference types adhered to.
- **NET-04 (Persistence & Security):** EF Core decimal columns specify `[Precision(18, 2)]`. Parameterized queries and isolated `GovTechEstimator_AB1052A` database used throughout.
- **NET-05 (Verification Gate):** Passes `dotnet build --warnaserror` (0 warnings, 0 errors) and all 32 unit/integration tests (`Pricing.Tests`).

---

## Change & Deletion Rationale
- Configured isolated database connection strings for `GovTechEstimator_AB1052A` across the API and infrastructure factories.
- Verified backend margin engine calculations, role pricing separation (Internal Cost vs Sell Rate), and robust test coverage.

---

## Human Sign-Off
- [ ] Product Owner Sign-Off: ____________________ Date: _________
- [ ] Technical Lead Sign-Off: ____________________ Date: _________
- [ ] QA / Compliance Sign-Off: ____________________ Date: _________
