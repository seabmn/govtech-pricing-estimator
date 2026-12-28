# AB#1082 — Portfolio Pipeline Dashboard & Win/Loss Margin Analytics (/dashboard)
- **Priority**: P2 | **Sponsor**: Commercial Director | **Status**: Ready
- **Scope**: `src/Pricing.Application`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`

## Behavioral Gherkin Scenarios

    Feature: Executive Portfolio Pipeline Dashboard

      Scenario: Commercial Director views aggregate pipeline value and weighted margin across all bids
        Given 4 saved estimates exist across Draft, InCommercialReview, and Approved statuses
        When a "CommercialDirector" opens "/dashboard"
        Then KPI summary cards display Total Pipeline Net Value, Average Gross Margin %, and Count by Status
        And when a "BidViewer" opens "/dashboard", internal margin KPIs are hidden

