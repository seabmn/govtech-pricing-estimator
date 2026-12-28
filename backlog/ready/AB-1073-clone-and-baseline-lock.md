# AB#1073 — Estimate Cloning, Starter Templates & Submitted Bid Baseline Lock
- **Priority**: P1 | **Sponsor**: Delivery Lead | **Status**: Ready
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`

## Behavioral Gherkin Scenarios

    Feature: Estimate Cloning and Submitted Bid Baseline Lock

      Scenario: Commercial Director locks a finalized estimate as a Submitted Bid
        Given a saved estimate "GDS Alpha Bid" exists in Draft status
        And the active persona is "CommercialDirector"
        When they invoke POST "/api/estimates/{id}/lock"
        Then the estimate status becomes "SubmittedLocked" with a UTC lock timestamp
        And any subsequent attempt to edit allocations, discounts, or delete the estimate returns HTTP 409 Conflict ProblemDetails

      Scenario: Delivery Manager clones a locked bid into a new editable draft
        Given "GDS Alpha Bid" is in "SubmittedLocked" status against rate card "v1.0"
        And rate card "v1.1" is now the latest active version
        When a "DeliveryManager" clicks "Clone Estimate" (POST "/api/estimates/{id}/clone")
        Then a new Draft estimate "GDS Alpha Bid (Copy)" is created with identical workstream allocations
        And the cloned draft is editable and linked to the current active rate card version

