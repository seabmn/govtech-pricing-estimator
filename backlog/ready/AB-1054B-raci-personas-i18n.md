# AB#1054B — RACI 3-Persona RBAC & Trilingual Localization (UI-15)
- **Priority**: P1 | **Sponsor**: Assurance Lead | **Status**: Ready | **Base Branch**: `epic/AB-1054-raci`
- **Scope**: `src/Pricing.Api/Controllers/EstimatesController.cs`, `src/client` (`raci.html`, `raci.ts`, `raci.scss`, `i18n.ts`)

## Behavioral Gherkin Scenarios

    Feature: RACI 3-Persona Access Control and Trilingual Localization

      Scenario: CommercialDirector and DeliveryManager have full RACI edit, reorder, and save access
        Given active persona is "CommercialDirector" or "DeliveryManager"
        When viewing "/raci" in "en-GB", "cy-GB", or "gd-GB"
        Then all headings, labels, "-- Select Role --", and all 7 SFIA role names render localized with inline-aligned "+ Add" button and >=260px Deliverable column

      Scenario: BidViewer sees read-only RACI view with mutating controls hidden and API 403 enforcement
        Given active persona is "BidViewer"
        When viewing "/raci"
        Then "Save RACI Matrix", "+ Add", "Up", "Down", and "Remove" buttons are hidden, dropdowns are disabled, and a localized GOV.UK inset read-only notice is displayed
        And direct PUT "/api/estimates/{id}/raci" calls return HTTP 403 Forbidden ProblemDetails
