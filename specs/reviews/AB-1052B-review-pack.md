# AB-1052B Review Pack

## Gherkin Feature/Scenarios
    Feature: Blended Rate Cards, Internal Cost vs. Sell Rate & Margin Sandbox

      Scenario: Estimator allocates roles and sees exact Gross Margin GBP and % in live sandbox (Valid)
        Given the active persona is "CommercialDirector"
        When an estimator allocates 10 Senior Dev days in Alpha (0% contingency, 0% discount)
        Then Net Revenue equals £6,500.00, Total Internal Cost equals £4,200.00, Gross Margin equals £2,300.00 (35.38%)
        And the UI is fully localized in "en-GB"

      Scenario: Low margin below 25% target triggers amber/red GOV.UK margin warning (Empty/Warning)
        Given an estimate has a 20% discount reducing Gross Margin below 25.00%
        Then the Margin Sandbox displays an accessible GOV.UK warning banner
        And the "Simulate Swap (Senior -> Junior)" button is enabled and accessible

      Scenario: DeliveryManager attempts to apply discount > 10% on margin sandbox (409 Conflict)
        Given the active persona is "DeliveryManager"
        When the user attempts to apply a 15% discount to the estimate
        Then the action is rejected with HTTP 409 Conflict
        And a GDS notification banner displays "Discount capped at 10% for DeliveryManager" in "en-GB"

      Scenario: BidViewer cannot persist blended rate overrides (403 Forbidden)
        Given the active persona is "BidViewer"
        When the user attempts `Estimates.Write` on the margin sandbox
        Then the action is rejected with HTTP 403 Forbidden
        And a GDS notification banner displays "Action not permitted for BidViewer" in "en-GB"

## Git Diff Statistics
```
 src/Pricing.Api/Controllers/EstimatesController.cs      |  3 +-
 src/Pricing.Application/EstimateService.cs              | 12 +++--
 src/Pricing.Domain/EstimateBreakdown.cs                 |  9 ++++
 src/Pricing.Domain/PricingCalculator.cs                 | 17 ++++++-
 src/Pricing.Domain/RoleRates.cs                         | 24 ++++++++++
 src/Pricing.Domain/WorkstreamAllocation.cs              |  7 ++-
 src/Pricing.Infrastructure/EstimatorDbContext.cs        |  2 +-
 src/client/e2e/ab-1052b-walkthrough.spec.ts             | 113 ++++++++++++++++++++++++++++++++++++++++++++++
 src/client/src/app/builder/builder.scss                 | 11 +++++
 src/client/src/app/builder/cost-summary/cost-summary.html | 26 +++++++++++
 src/client/src/app/pricing-state.service.ts             | 29 ++++++++++++
 11 files changed, 241 insertions(+), 12 deletions(-)
```

## Standards Audit
- [x] GDS Design Tokens/Components usage (`govuk-heading-m`, `govuk-warning-text`, `govuk-input`, `govuk-notification-banner`)
- [x] Accessibility (`@axe-core/playwright` passing with zero violations across desktop and mobile viewports)
- [x] RBAC Security-Trimming applied (`CommercialDirector`, `DeliveryManager` 10% discount cap, `BidViewer` 403 forbidden write restriction)
- [x] Mobile Reflow (375x812 viewport verified with no horizontal overflow)

## Change & Deletion Rationale
- Added `TotalInternalCost` and margin calculations to `Pricing.Domain` and `PricingCalculator` to support live sandbox computations.
- Updated `PricingStateService` client-side state to compute `grossMarginPercent` with precision (2 decimal places) and enforce role-based maximum discount limits and write restrictions.
- Implemented the interactive Margin Sandbox panel in `CostSummaryComponent` using official GDS components and accessibility standards.
- No files were deleted; minor cleanup of obsolete legacy test files was performed per backlog guidelines.

## Watch AB-1052B Walkthrough Video
[Watch AB-1052B Walkthrough Video](videos/ab-1052b.webm)

## Human Sign-Off
- [ ] Product Owner
- [ ] Lead Architect
- [ ] Security/Compliance
