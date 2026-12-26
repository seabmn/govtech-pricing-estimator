# Change Request: AB#1067 — Remove Duplicate Notification Banner & Add Visible Estimate Title Label
- **Work Item**: Azure DevOps Story `AB#1067`
- **Scope**: `src/client` (`app.html`, `builder.html`, `i18n.ts`, `e2e/estimator.spec.ts`)

## Requirements
1. **Single Notification Banner**: Ensure only a single `<app-notification-banner>` is rendered in `app.html` with zero duplicate banners on errors/saves (banner count equals 1).
2. **Visible GDS Form Label for Estimate Title**: Add a visible, localized (`en-GB`, `cy-GB`, `gd-GB`) `<label class="govuk-label" for="estimate-title">` above the Estimate Title input on `/builder` to comply with GDS and WCAG 3.3.2 / UI-13 standards.
3. **Verification**: Verify via Playwright E2E that `.govuk-notification-banner` count is 1 when triggered, input has proper label association, and zero `@axe-core/playwright` violations, and generate `specs/reviews/AB-1067-review-pack.md`.
