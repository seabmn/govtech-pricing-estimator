# AB#1056 — Multi-Year Framework Indexation Uplift (Year 1–3)
- **Priority**: P2 | **Sponsor**: Commercial Director | **Status**: Ready
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`

## Requirements
1. Support multi-year public-sector call-off contracts (`ContractYear`: `1`, `2`, `3`) on `Estimate` and per allocation row, applying compound annual uplift `Rate * (1 + AnnualUpliftRate)^(Year - 1)` sourced from the linked `RateCardVersion.DefaultAnnualUpliftPercent` (`decimal`, rounded `MidpointRounding.AwayFromZero`).
2. Persist `ContractYear` in SQL Server 2025 via a non-destructive EF Core migration (`defaultValue: 1`) and display clear Year 1 / Year 2 / Year 3 uplift badges and subtotals in `/builder` and `/estimates` (`en-GB`, `cy-GB`, `gd-GB`).

## Behavioral Gherkin Scenarios

    Feature: Multi-Year Framework Compound Indexation

      Scenario: Year 2 and Year 3 allocations apply compound uplift from active Rate Card Version
        Given rate card "v1.0" has Senior Dev at £650.00/day and DefaultAnnualUpliftPercent of 5.00%
        When an estimator allocates 10 Senior Dev days in Year 1, 10 days in Year 2, and 10 days in Year 3
        Then Year 1 line total equals £6,500.00 (£650.00/day)
        And Year 2 line total equals £6,825.00 (£682.50/day)
        And Year 3 line total equals £7,166.30 (£716.63/day)

      Scenario: Invalid contract year outside 1..5 is rejected by domain invariants
        When an estimator submits an allocation with ContractYear 0 or 6
        Then the API rejects the request with HTTP 400 Bad Request ProblemDetails

