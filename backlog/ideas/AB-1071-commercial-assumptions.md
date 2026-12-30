# AB#1071 — G-Cloud & DOS Commercial Assumptions & Exclusions Register
- **Priority**: P2 | **Sponsor**: Commercial Director | **Status**: Ready
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`

## Behavioral Gherkin Scenarios

    Feature: G-Cloud and DOS Bid Assumptions Register

      Scenario: Estimator attaches standard public-sector assumptions to an estimate
        Given an estimate in "/builder"
        When the estimator selects standard assumption "Client provides SC-cleared Product Owner" and adds a custom exclusion "Legacy data migration excluded"
        And saves the estimate
        Then both items persist in SQL Server 2025 and reload when reopening the estimate

      Scenario: Exported Markdown and CSV proposals include all attached assumptions
        Given a saved estimate has 2 attached commercial assumptions
        When a user exports the estimate via GET "/api/estimates/{id}/export?format=md"
        Then the exported document includes an "Assumptions & Exclusions" section listing both items

      Scenario: BidViewer cannot modify assumptions on a saved estimate
        Given the active persona is "BidViewer"
        When they attempt to add or remove an assumption on an estimate
        Then the API rejects the request with HTTP 403 Forbidden ProblemDetails

