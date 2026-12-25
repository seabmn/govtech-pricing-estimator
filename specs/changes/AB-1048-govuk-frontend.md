# Change Request: AB#1048 — Official `govuk-frontend` Design System Integration
- **Work Item**: Azure DevOps Story `AB#1048`
- **Scope**: `src/client` (`UI-01`..`UI-10`)
## Requirements
1. Install the official `govuk-frontend` npm package inside `src/client` and load `node_modules/govuk-frontend/dist/govuk/govuk-frontend.min.css` in `src/client/angular.json` (`styles` array) so official GDS typography, spacing, focus states, and components apply globally without Sass warnings.
2. Refactor templates across `app.html`, `builder.html`, `role-palette.html`, `workstream-board.html`, `cost-summary.html`, `estimates.html`, and `rate-card.html` to use authentic GOV.UK Design System classes (`govuk-header`, `govuk-phase-banner`, `govuk-tag`, `govuk-main-wrapper`, `govuk-heading-l`, `govuk-heading-m`, `govuk-button`, `govuk-button--secondary`, `govuk-button--warning`, `govuk-input`, `govuk-select`, `govuk-label`, `govuk-table`, `govuk-notification-banner`, `govuk-footer`) while restoring the 3-column desktop grid (`>= 768px`) and `375x812` mobile single-column stack.
3. Preserve all `en-GB`, `cy-GB`, and `gd-GB` translations, Active User Role permissions, SQL Server REST calls, and zero `@axe-core/playwright` WCAG 2.2 AA violations.
4. Generate `specs/reviews/AB-1048-review-pack.md` with unquoted Markdown image links (`![Before](assets/AB-1048-before.png)`) showing the transformation from unstyled 1994 HTML to official GOV.UK styling.
