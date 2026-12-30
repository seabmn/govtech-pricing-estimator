# AB#1083 — Read-Only Client Tender Portal Share Link (/portal/:shareToken)
- **Priority**: P3 | **Sponsor**: Bid Lead & Security Lead | **Status**: Ready
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`

## Behavioral Gherkin Scenarios

    Feature: Expiring Read-Only Client Tender Share Link

      Scenario: Commercial Director generates a 7-day customer-safe share link
        Given an approved estimate exists
        When a "CommercialDirector" generates a client portal token expiring in 7 days
        And an external reviewer opens "/portal/{shareToken}"
        Then the portal renders a read-only GDS summary with zero internal cost/margin data
        And an expired token returns HTTP 410 Gone

