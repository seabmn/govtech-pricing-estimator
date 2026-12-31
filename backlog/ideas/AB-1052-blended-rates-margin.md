# AB#1052 — Blended Rate Cards, Supplier Cost vs. Sell Rate & Margin Sandbox
- **Priority**: P1 | **Sponsor**: Commercial Director | **Status**: Ready
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`
## Requirements
1. Extend role pricing in `Pricing.Domain` (`RoleRates` & `PricingCalculator`) and SQL Server 2025 so every role tracks both **Internal Cost Rate (£/day)** (cost to supplier) and **Customer Sell Rate (£/day)**, plus optional **Blended Customer Day Rate** mode.
2. Compute exact `TotalInternalCost`, `GrossMarginAmount` (`NetRevenue - TotalInternalCost`), and `GrossMarginPercent` (`decimal`, rounded `MidpointRounding.AwayFromZero`) in `EstimateBreakdown`.
3. Add an interactive **Blended Rate & Margin Sandbox** panel on `/builder` showing live £ and % margin, target minimum margin threshold (e.g., `25%` amber/red warning if breached), and one-click "Simulate Swap (Senior -> Junior)" so estimators can test role permutations to hit required margin.

## First-Pass Verification Artifacts (AB-1052)
- **E2E Spec**: `src/client/e2e/ab-1052-walkthrough.spec.ts` (run via `npx playwright test e2e/ab-1052-walkthrough.spec.ts` only; include `data-testid="e2e-caption"` step overlays with 2500ms holds).
- **Screenshots**: `specs/reviews/assets/AB-1052.webm` and `specs/reviews/assets/AB-1052.webm`.
- **Video**: `specs/reviews/videos/ab-1052.webm` (single self-contained walkthrough video for AB-1052 only).
- **Review Pack**: `specs/reviews/AB-1052-review-pack.md` containing `git diff --stat master`, 3-Outcome test proof, and working relative links to all 3 media artifacts.


## Behavioral Gherkin Scenarios

    Feature: Blended Rate Cards, Internal Cost vs. Sell Rate & Margin Sandbox

      Scenario: Estimator allocates roles and sees exact Gross Margin GBP and % in live sandbox
        Given Senior Dev has Internal Cost £420.00/day and Sell Rate £650.00/day
        When an estimator allocates 10 Senior Dev days in Alpha (0% contingency, 0% discount)
        Then Net Revenue equals £6,500.00, Total Internal Cost equals £4,200.00, Gross Margin equals £2,300.00 (35.38%)

      Scenario: Low margin below 25% target triggers amber/red GOV.UK margin warning
        Given an estimate has a 20% discount reducing Gross Margin below 25.00%
        Then the Margin Sandbox displays an accessible GOV.UK warning banner and "Simulate Swap (Senior -> Junior)" button

      Scenario: BidViewer cannot persist blended rate overrides (403 Forbidden / UI-15)
        Given the active persona is "BidViewer"
        Then mutating margin sandbox save actions are hidden and rejected with HTTP 403 Forbidden on direct API calls

## Approved Design & Mockup Reference
- **Global Design System:** specs/design/DESIGN-SYSTEM.md (_design-tokens.scss + components.css)
- **Approved UI Mockup:** specs/mockups/wave1-commercial-margin.html (**Variant B**: Expandable Phase Accordions + Optional Payment Milestones Toggle + Grand Summary Footer; see specs/mockups/MOCKUP-DECISIONS.md)

