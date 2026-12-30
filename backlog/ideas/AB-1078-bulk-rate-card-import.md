# AB#1078 — Bulk CSV Rate Card Import & Validation Preview (/rate-card/import)
- **Priority**: P2 | **Sponsor**: Commercial Director | **Status**: Ready
- **Scope**: `src/Pricing.Application`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`

## Behavioral Gherkin Scenarios

    Feature: Bulk CSV Rate Card Import with Validation Preview

      Scenario: Commercial Director previews and publishes a new Rate Card Version from CSV
        Given the active persona is "CommercialDirector"
        When they upload a valid SFIA CSV file with 12 roles and version label "v2.0"
        Then the preview table highlights day-rate deltas vs "v1.0" before committing
        And confirming creates immutable RateCardVersion "v2.0"

      Scenario: Malformed CSV or negative day rate returns row-level validation errors
        Given a CSV row contains a negative sell rate "-£400"
        When uploaded to POST "/api/rate-card-versions/import-preview"
        Then the API returns HTTP 400 ProblemDetails identifying the exact failing CSV row number

