# AB#1094 — SFIA Rate Card Layout Polish & 3-Persona Role UX (UI-15)
- **Priority**: P1 | **Sponsor**: Product Owner | **Status**: Ready
- **Scope**: `src/client` (`rate-card.html`, `rate-card.scss`, `builder.html`, `role-palette.html`, `estimates.html`, `i18n.ts`, `e2e/ab-1094-walkthrough.spec.ts`)

## Behavioral Gherkin Scenarios

    Feature: SFIA Rate Card Polish and Explicit 3-Persona Role UX

      Scenario: CommercialDirector sees all 7 SQL SFIA roles, inline Locked badge, localized headers, and full publish/delete controls
        Given the active persona is "CommercialDirector"
        When the user opens "/rate-card" in "en-GB", "cy-GB", or "gd-GB"
        Then table headers display localized "Role" and "Daily Rate" (never raw keys)
        And the "Locked (Immutable)" badge aligns inline without wrapping
        And all 7 seeded SQL SFIA roles render with accurate day rates and "Publish New Version" is visible

      Scenario: DeliveryManager can edit and save estimates (up to 10% discount) but cannot delete estimates or publish rate cards
        Given the active persona is "DeliveryManager"
        When the user visits "/builder", "/estimates", and "/rate-card"
        Then "Save Estimate" and "+ Add" are visible on "/builder", while "Delete" on "/estimates" and "Publish New Version" on "/rate-card" are hidden (UI-15)

      Scenario: BidViewer sees clean read-only notice with mutating buttons hidden across all pages and passes 375x812 mobile reflow + axe-core
        Given the active persona is "BidViewer"
        When the user visits "/builder", "/estimates", and "/rate-card"
        Then mutating buttons ("Save Estimate", "Delete", "+ Add", "Publish New Version") are hidden and a read-only GOV.UK inset notice is shown
        And switching to mobile viewport 375x812 confirms zero horizontal overflow and zero @axe-core/playwright WCAG 2.2 AA violations
