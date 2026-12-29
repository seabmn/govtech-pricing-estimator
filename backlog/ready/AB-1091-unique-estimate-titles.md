# AB#1091 — Unique Estimate Titles with Auto-Version Suggestion (v2, v3)
- **Priority**: P1 | **Sponsor**: Product Owner | **Status**: Ready
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`

## Behavioral Gherkin Scenarios

    Feature: Unique Estimate Titles with Automatic Version Suggestion

      Scenario: Creating an estimate with an existing title suggests the next version (v2, v3)
        Given a saved estimate titled "GDS Alpha Bid" already exists in SQL Server
        When a user attempts to save a new estimate also titled "GDS Alpha Bid"
        Then the API returns HTTP 409 Conflict ProblemDetails with suggestedTitle "GDS Alpha Bid v2"
        And the UI updates the title input to "GDS Alpha Bid v2" with an accessible GOV.UK notice

      Scenario: Re-saving an existing estimate keeps its own title without false conflict
        Given an existing estimate "GDS Alpha Bid" is loaded in "/builder"
        When the user modifies allocations and clicks "Save Estimate"
        Then the update succeeds with HTTP 200 OK
