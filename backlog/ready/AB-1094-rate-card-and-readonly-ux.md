# AB#1094 — SFIA Rate Card Layout Polish & Read-Only Persona UX (UI-15)
- **Priority**: P1 | **Sponsor**: Product Owner | **Status**: Ready
- **Scope**: `src/client` (`rate-card.html`, `rate-card.scss`, `builder.html`, `estimates.html`, `i18n.ts`, `e2e/ab-1094-walkthrough.spec.ts`)

## Behavioral Gherkin Scenarios

    Feature: SFIA Rate Card Polish and Read-Only Role UX

      Scenario: Rate Card renders localized Role/Daily Rate headers, inline Locked tag, and all 7 SQL roles
        Given the user opens "/rate-card" in "en-GB", "cy-GB", or "gd-GB"
        Then table headers display localized "Role" and "Daily Rate" (never raw keys)
        And the "Locked (Immutable)" badge aligns inline without wrapping
        And all 7 seeded SQL SFIA roles render with accurate day rates

      Scenario: BidViewer sees clean read-only notice with mutating buttons hidden across all pages
        Given the active persona is "BidViewer"
        When the user visits "/builder", "/estimates", "/rate-card", and "/raci"
        Then mutating buttons ("Save Estimate", "Delete", "+ Add") are hidden and a read-only GOV.UK inset notice is shown
