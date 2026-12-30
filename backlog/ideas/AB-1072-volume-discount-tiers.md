# AB#1072 — Framework Volume Rebate & Spend-Tier Discount Rules
- **Priority**: P2 | **Sponsor**: Commercial Director | **Status**: Ready
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`

## Behavioral Gherkin Scenarios

    Feature: Framework Volume Rebate Tiers

      Scenario: Volume rebate applies automatically when subtotal crosses framework threshold
        Given the active Rate Card Version defines a 2.00% volume rebate above £100,000.00 and 4.00% above £250,000.00
        When an estimate reaches a subtotal of £120,000.00 with 0% discretionary discount
        Then PricingCalculator applies a £2,400.00 (2.00%) framework volume rebate before UK VAT

      Scenario: Discretionary discount stacks cleanly without exceeding maximum persona discount cap
        Given the active persona is "DeliveryManager" with a 10% maximum discretionary discount
        When the estimate qualifies for a 2% volume rebate and the user applies an 8% discretionary discount
        Then both discounts are itemized separately in EstimateBreakdown

