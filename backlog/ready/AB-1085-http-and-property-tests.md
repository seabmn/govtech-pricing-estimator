# AB#1085 — Full-Stack HTTP Integration Tests (WebApplicationFactory) & Financial Property Tests (FsCheck)
- **Priority**: P2 | **Sponsor**: Principal Architect & QA Lead | **Status**: Ready
- **Scope**: `tests/Pricing.Tests` (`Pricing.Tests.csproj`, `ApiIntegrationTests.cs`, `PricingPropertyTests.cs`)

## Behavioral Gherkin Scenarios

    Feature: Full-Stack HTTP Pipeline and Randomized Financial Property Verification

      Scenario: WebApplicationFactory verifies real HTTP routing, persona RBAC, and ProblemDetails
        Given an in-process TestServer via WebApplicationFactory<Program> backed by SQL Server 2025
        When a "BidViewer" sends POST "/api/estimates" over HTTP
        Then the HTTP pipeline returns status 403 Forbidden with Content-Type "application/problem+json"
        And when a "CommercialDirector" sends POST "/api/estimates" over HTTP
        Then the HTTP pipeline returns status 201 Created and persists the record in SQL Server

      Scenario: FsCheck proves financial rounding invariants across 100 randomized estimate inputs
        Given 100 randomized combinations of Days (0..500), DayRates (£100..£2500), Contingency (0..35%), and Discount (0..25%)
        When PricingCalculator computes EstimateBreakdown for every generated input
        Then GrossTotal always equals NetTotal + VatAmount to exact 2-decimal GBP precision
