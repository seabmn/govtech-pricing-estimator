# Change Request: AB#1045 — Multi-Page Navigation & GDS / GOV.UK Service Branding
- **Work Item**: Azure DevOps Story `AB#1045`
- **Scope**: `src/client` (`UI-01`..`UI-10`)
## Requirements
1. Implement authentic GDS / GOV.UK service branding (`UI-09`): `#0B0C0C` crown-style top header with service title, `BETA` phase banner, primary navigation bar with `aria-current="page"`, and public-sector footer.
2. Split the single-page app into at least two routed Angular pages (`app.routes.ts` with `RouterOutlet` and `RouterLink`):
   - `/builder` (**Estimate Builder**): Role Palette, Drag-and-Drop / Touch Workstream Board, and Live Cost Summary.
   - `/estimates` (**Saved Estimates Register**): Full-page searchable/filterable table of saved SQL Server estimates with Gross Total, Creation Date, Load into Builder action, and Delete action.
   - `/rate-card` (**SFIA Day-Rate Card**): Read-only reference table of all SQL Server day rates (`GET /api/roles`) with localized descriptions.
3. Localize all navigation links, page headings, and ARIA attributes in `en-GB`, `cy-GB`, and `gd-GB`.
4. Verify zero `@axe-core/playwright` violations across all 3 routes (`1280x800` and `375x812`) and generate `specs/reviews/AB-1045-review-pack.md` with Before/After screenshots.
