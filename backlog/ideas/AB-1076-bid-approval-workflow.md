# AB#1076 — Executive Bid Governance Workflow (Draft -> Review -> Approved)
- **Priority**: P1 | **Sponsor**: Commercial Director | **Status**: Ready
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`

## Behavioral Gherkin Scenarios

    Feature: Executive Bid Governance and Approval Workflow

      Scenario: Delivery Manager submits a Draft estimate for Commercial Review
        Given a saved estimate exists in "Draft" status
        And the active persona is "DeliveryManager"
        When they invoke POST "/api/estimates/{id}/submit-review"
        Then the estimate status transitions to "InCommercialReview"

      Scenario: Only Commercial Director can approve an estimate in Commercial Review
        Given an estimate is in "InCommercialReview" status
        When a "DeliveryManager" invokes POST "/api/estimates/{id}/approve"
        Then the API rejects the request with HTTP 403 Forbidden ProblemDetails
        When a "CommercialDirector" invokes POST "/api/estimates/{id}/approve"
        Then the estimate status becomes "Approved" with ApproverPersona and ApprovedAtUtc recorded

