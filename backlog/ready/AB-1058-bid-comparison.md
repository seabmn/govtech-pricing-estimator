# AB#1058 — Side-by-Side Bid Option Comparison (/compare)
- **Priority**: P3 | **Sponsor**: Bid Lead | **Status**: Ready
- **Scope**: `src/Pricing.Application`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`

## Requirements
1. Add a routed page `/compare` (**Compare Options**) in `app.routes.ts` and the GOV.UK primary navigation bar (`en-GB`, `cy-GB`, `gd-GB`).
2. Allow selecting 2–3 saved estimates from dropdowns (`<label class="govuk-label">` per `UI-13`) and render an accessible GOV.UK comparison table contrasting Rate Card Version, Commercial Model (T&M vs. Fixed Price), Total Days, Contingency, Discount, Net Total, VAT, Gross Total, Gross Margin %, and GBP variance (`+£X / -£Y`) relative to Baseline Option A.

## Behavioral Gherkin Scenarios

    Feature: Side-by-Side Bid Option Comparison

      Scenario: Bid Lead compares a T&M option against a Fixed Price option
        Given Option A is a saved T&M estimate with Gross Total £48,000.00
        And Option B is a saved Fixed Price estimate with Gross Total £55,200.00
        When the user navigates to "/compare" and selects Option A and Option B
        Then the GOV.UK comparison table displays both options side-by-side
        And the variance row highlights Option B as "+£7,200.00 (+15.0%)" vs Option A
        And the page passes @axe-core/playwright with zero WCAG 2.2 AA violations

