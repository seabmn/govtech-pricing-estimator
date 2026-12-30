# Defect: AB#1060 — Replace Native `window.alert()` with Accessible GDS Notification Banner
- **Priority**: P1 | **Sponsor**: Accessibility & UX Lead | **Status**: Ready (Defect)
- **Scope**: `src/client` (`UI-04`, `UI-12`)
## Requirements
1. Remove all `window.alert()`, `window.confirm()`, and `window.prompt()` calls across `src/client`.
2. Render an accessible inline `govuk-notification-banner` (`govuk-notification-banner--success` for saves/updates, error summary banner for failures) localized in `en-GB`, `cy-GB`, and `gd-GB` with `role="alert"` / `aria-live="polite"`.
3. Verify via Playwright E2E that saving an estimate displays the inline GOV.UK banner with zero `@axe-core/playwright` violations.

