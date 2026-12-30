# AB#1054A — Core RACI Matrix Persistence, SortOrder & Estimate Selector
- **Priority**: P1 | **Sponsor**: Assurance Lead | **Status**: Ready | **Base Branch**: `epic/AB-1054-raci`
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client` (`raci.ts`, `raci.html`, `raci.scss`, `app.routes.ts`, `app.html`), `tests/Pricing.Tests`

## Behavioral Gherkin Scenarios

    Feature: Core RACI Matrix Persistence and Estimate Selector

      Scenario: User selects a saved estimate, assigns RACI roles across the 5 mandatory GDS deliverables, and saves in order
        Given saved estimates exist in SQL Server and active persona is "CommercialDirector"
        When the user opens "/raci", selects an estimate from "#raci-estimate-select" (formatted "Title — £GrossTotal (dd MMM HH:mm)"), assigns roles from all 7 SFIA roles, reorders rows using Up/Down buttons, and clicks "Save RACI Matrix"
        Then the RACI matrix persists in SQL Server with exact SortOrder and reloads in identical order with a green GOV.UK success banner

      Scenario: New estimate initializes with 5 mandatory GDS deliverables and blank "-- Select Role --" dropdowns
        Given a newly created estimate with no saved RACI rows
        When opened in "/raci"
        Then all 5 mandatory GDS deliverables appear with "-- Select Role --" selected across R, A, C, and I (zero blank boxes)
