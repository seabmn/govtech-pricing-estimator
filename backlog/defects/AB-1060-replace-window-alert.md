# Defect: AB#1060 — Replace Native `window.alert()` with Accessible GDS Notification Banner
- **Priority**: P1 | **Sponsor**: Accessibility & UX Lead | **Status**: Ready (Defect)
- **Scope**: `src/client` (`UI-04`, `UI-12`)
## Problem Description
Saving or failing to save an estimate currently triggers a blocking native `window.alert()` modal (`localhost:4200 says: Estimate saved successfully!`), which disrupts keyboard focus, breaks screen-reader flow, and violates GOV.UK Design System patterns.
## Acceptance Criteria
1. Remove all `window.alert()` / `window.confirm()` calls from `src/client`.
2. Render an accessible inline `govuk-notification-banner` (`govuk-notification-banner--success` for saves/updates, error summary banner for failures) localized in `en-GB`, `cy-GB`, and `gd-GB`.
3. Verify via Playwright E2E that saving an estimate displays the inline GOV.UK banner with zero `@axe-core/playwright` violations.
