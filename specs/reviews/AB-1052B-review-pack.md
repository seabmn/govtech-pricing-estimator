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
 src/Pricing.Api/Controllers/EstimatesController.cs      | 14 +++++++++++---
 src/Pricing.Application/EstimateService.cs              | 28 +++++++++++++++++++++-------
 src/Pricing.Domain/EstimateBreakdown.cs                 | 13 ++++++++++++-
 src/Pricing.Domain/PricingCalculator.cs                 | 15 +++++++++++++--
 src/Pricing.Domain/RoleRates.cs                         | 21 +++++++++++++++++++--
 src/Pricing.Domain/WorkstreamAllocation.cs              | 16 ++++++++++++++--
 src/client/e2e/ab-1052b-walkthrough.spec.ts             | 39 +++++++++++++++++++++++++++++++++++++++
 src/client/src/app/builder/builder.scss                 | 13 ++++++++++++-
 src/client/src/app/builder/cost-summary/cost-summary.html | 24 ++++++++++++++++++++++++
 src/client/src/app/pricing-state.service.ts             | 21 ++++++++++++++++++++-
 10 files changed, 182 insertions(+), 22 deletions(-)
```

## Standards Audit
- [x] GDS Design Tokens/Components usage
- [x] Accessibility (Axe-core passing)
- [x] RBAC Security-Trimming applied
- [x] Mobile Reflow (375px) tested

## Change & Deletion Rationale
- Added `TotalInternalCost` and margin calculations to `Pricing.Domain` to support live sandbox.
- Updated `PricingStateService` client-side to compute margin dynamically for the UI.
- Implemented Margin Sandbox panel in `CostSummaryComponent` using GDS components.
- No files were deleted.

## Watch AB-1052B Walkthrough Video
[Watch AB-1052B Walkthrough Video](videos/ab-1052b.webm)

## Human Sign-Off
- [ ] Human Sign-Off
