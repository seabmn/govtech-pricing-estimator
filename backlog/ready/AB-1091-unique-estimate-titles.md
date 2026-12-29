# AB#1091 — Unique Estimate Titles with Auto-Version Suggestion (v2, v3)
- **Priority**: P1 | **Sponsor**: Product Owner | **Status**: Ready
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`

## Technical Contract
1. **Database & Domain Uniqueness**: Add a unique index on `Estimate.Title` via a non-destructive EF Core migration (deduplicating any existing seeded/duplicate titles first in `Up()` if needed) and check case-insensitive title uniqueness in `EstimateService.CreateEstimateAsync` and `UpdateEstimateAsync` (excluding `id` on update).
2. **RFC 7807 `ProblemDetails` Response**: When a duplicate title is submitted, throw a `DomainException` (or custom `DuplicateTitleException : DomainException`) with HTTP `409 Conflict` and `ProblemDetails.Extensions["suggestedTitle"]` set to the next available version (`"<Title> v2"`, `"<Title> v3"`, etc.).
3. **Angular Auto-Version UX**: When `PricingStateService.saveEstimate()` receives `409` with `err.error?.suggestedTitle`, update `estimateTitle` to `suggestedTitle` and display an accessible GOV.UK banner informing the user of the suggested version name.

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

      Scenario: BidViewer cannot create or rename estimates (403 Forbidden / UI-15)
        Given the active persona is "BidViewer"
        Then mutating Save controls are hidden in the UI and direct POST calls return HTTP 403 Forbidden
