# AB#1080 — Resource Utilization & Monthly Burn-Rate Forecast Chart
- **Priority**: P2 | **Sponsor**: Finance & Delivery Lead | **Status**: Ready
- **Scope**: `src/Pricing.Application`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`

## Behavioral Gherkin Scenarios

    Feature: Monthly Burn-Rate and FTE Utilization Forecast

      Scenario: Scheduled workstreams generate an accessible monthly GBP spend and FTE table/chart
        Given an estimate has Discovery (Jan 2027) and Alpha (Feb–Mar 2027) with confirmed working days
        When the user views the "Cashflow & Utilization" tab on "/builder"
        Then monthly GBP revenue, internal cost, and peak FTE headcount are displayed per calendar month
        And an accessible HTML data table accompanies any visual chart for screen-reader parity

