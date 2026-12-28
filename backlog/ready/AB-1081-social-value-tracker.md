# AB#1081 — Public-Sector Social Value & Sustainability Commitments Tracker
- **Priority**: P3 | **Sponsor**: Bid Lead | **Status**: Ready
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`

## Behavioral Gherkin Scenarios

    Feature: PPN 06/20 Social Value Commitments Tracker

      Scenario: Estimator records TOMs Social Value commitments against a bid
        Given an estimate in "/builder"
        When the estimator adds "2 Apprentice Placements (Digital)" and "Carbon Net-Zero Cloud Hosting" commitments
        Then the commitments persist with the estimate and appear in the Markdown bid export

