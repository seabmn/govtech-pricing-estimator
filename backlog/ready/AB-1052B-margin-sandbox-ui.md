# AB#1052B — Margin Sandbox UI

- **Priority**: P1 | **Sponsor**: Commercial Director | **Status**: In Progress
- **Scope**: `src/client/src/app/builder/`
- **Granular RBAC**:
  - `CommercialDirector`: `Estimates.Read`, `Estimates.Write`, `Estimates.Delete`, `RateCards.Publish`, `Margin.Override`
  - `DeliveryManager`: `Estimates.Read`, `Estimates.Write`, `Margin.View` (Discount capped at 10%)
  - `BidViewer`: `Estimates.Read`
- **Localization**: `en-GB`, `cy-GB`, `gd-GB`

## Requirements
1. Add an interactive **Blended Rate & Margin Sandbox** panel on `/builder` showing live £ and % margin, target minimum margin threshold (e.g., `25%` amber/red warning if breached), and one-click "Simulate Swap (Senior -> Junior)" so estimators can test role permutations to hit required margin.
2. **Mobile Reflow**: Ensure sandbox layout stacks vertically (`375x812`) without overflow.

## Behavioral Gherkin Scenarios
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
