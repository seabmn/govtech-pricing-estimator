# AB#1079 — Starter Bid Templates Library (Discovery, Alpha, Beta Live Squads)
- **Priority**: P2 | **Sponsor**: Delivery Lead | **Status**: Ready
- **Scope**: `src/Pricing.Application`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`

## Behavioral Gherkin Scenarios

    Feature: Pre-Configured GovTech Squad Templates

      Scenario: Estimator creates an estimate from "GDS 8-Week Discovery Squad" template
        Given the active persona is "DeliveryManager"
        When they select "GDS 8-Week Discovery Squad" from the Create Estimate template picker
        Then a new draft estimate is populated with Product Manager, Delivery Manager, User Researcher, Interaction Designer, and Technical Architect allocations
        And all day rates calculate against the latest active Rate Card Version

