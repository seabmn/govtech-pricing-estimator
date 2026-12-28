# Defect: AB#1067 — Remove Duplicate Notification Banner & Label Estimate Title Field
- **Priority**: P1 | **Sponsor**: Product Owner | **Status**: Ready (Defect)
- **Scope**: `src/client` (`app.html`, `builder.html`, `i18n.ts`, `e2e/estimator.spec.ts`)
## Problem Description
1. Two `<app-notification-banner>` instances are rendered simultaneously (in `app.html` and `builder.html`), causing duplicate banners on errors/saves.
2. The Estimate Title text box on `/builder` lacks a visible GOV.UK label (`Estimate Title`), making it unclear how users name their estimate.
## Acceptance Criteria
1. Keep a single `<app-notification-banner>` in `app.html` and remove any duplicate from `builder.html`.
2. Add a localized (`en-GB`, `cy-GB`, `gd-GB`) visible `<label class="govuk-label" for="estimate-title">` above the Estimate Title input on `/builder`.
3. Verify via Playwright E2E that `locator('.govuk-notification-banner')` has count `1` when triggered and zero `@axe-core/playwright` violations, and generate `specs/reviews/AB-1067-review-pack.md`.

