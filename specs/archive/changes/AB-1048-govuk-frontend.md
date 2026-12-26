# Change Request: AB#1048 — Official `govuk-frontend` Design System Integration & UI Refinement
- **Work Item**: Azure DevOps Story `AB#1048`
- **Scope**: `src/client` (`UI-01`..`UI-10`)
## Requirements
1. Install the official `govuk-frontend` npm package inside `src/client` and load `node_modules/govuk-frontend/dist/govuk/govuk-frontend.min.css` in `src/client/angular.json` (`styles` array) so official GDS typography, spacing, focus states, and components apply globally without Sass warnings.
2. Refactor templates and styles across `app.html`, `builder.html`, `role-palette.html`, `workstream-board.html`, `cost-summary.html`, `estimates.html`, and `rate-card.html` to use authentic GOV.UK Design System classes while restoring the 3-column desktop layout (`max-width: 1400px`, full-width columns with zero excessive side margins).
3. Style child components (`role-palette`, `workstream-board`, `cost-summary`) with crisp white cards, borders, padding, and spacing so text never collides (ensuring 'Junior Dev £450.00/day' and 'Subtotal £0.00' labels and GBP figures are cleanly separated using `display: flex; justify-content: space-between; align-items: center; gap: 1rem;`).
4. Arrange the 4 workstreams (Discovery, Alpha, Beta, Live) into a 2x2 grid on desktop (`>= 900px`) with visible dashed drop-zone borders (`2px dashed #1d70b8`).
5. Style all primary buttons (Save Estimate, + Add) in GOV.UK green (`#00703C`) and secondary buttons (New Estimate) in GOV.UK grey (`#F3F2F1`) with proper padding and borders.
6. Preserve all `en-GB`, `cy-GB`, and `gd-GB` translations, Active User Role permissions, SQL Server REST calls, and zero `@axe-core/playwright` WCAG 2.2 AA violations.
7. Generate `specs/reviews/AB-1048-review-pack.md` with unquoted Markdown image links (`![Before](assets/AB-1048-before.png)` and `![After](assets/AB-1048-after.png)`).
