# Story Review Pack: AB-1048 — Official `govuk-frontend` Design System Integration & UI Refinement

## 1. Specification Delta
- **Summary**: Refactored Angular UI layouts, child component ViewEncapsulation isolation, 3-column builder container width (`max-width: 1400px`), workstream 2x2 desktop grid (`>= 900px`) with dashed drop-zone borders (`2px dashed #1d70b8`), flex `space-between` alignment for role rates and summary rows (`Junior Dev £450.00/day`, `Subtotal £0.00`), official GOV.UK green primary buttons (`#00703C`) and secondary buttons (`#F3F2F1`), and replaced stock Crown Copyright / Open Government Licence footer boilerplate with localized (en-GB, cy-GB, gd-GB) internal tooling attribution (`GovTech Pricing Estimator — Internal Bid & Commercial Tooling` & `© 2026 GovTech Engineering`) per UI-11.
- **Git Diff (`specs/`)**:
```diff
diff --git a/specs/changes/AB-1048-govuk-frontend.md b/specs/changes/AB-1048-govuk-frontend.md
index effd624..8d43212 100644
--- a/specs/changes/AB-1048-govuk-frontend.md
+++ b/specs/changes/AB-1048-govuk-frontend.md
@@ -1,8 +1,11 @@
-﻿# Change Request: AB#1048 — Official `govuk-frontend` Design System Integration
+﻿# Change Request: AB#1048 — Official `govuk-frontend` Design System Integration & UI Refinement
 - **Work Item**: Azure DevOps Story `AB#1048`
 - **Scope**: `src/client` (`UI-01`..`UI-10`)
 ## Requirements
 1. Install the official `govuk-frontend` npm package inside `src/client` and load `node_modules/govuk-frontend/dist/govuk/govuk-frontend.min.css` in `src/client/angular.json` (`styles` array) so official GDS typography, spacing, focus states, and components apply globally without Sass warnings.
-2. Refactor templates across `app.html`, `builder.html`, `role-palette.html`, `workstream-board.html`, `cost-summary.html`, `estimates.html`, and `rate-card.html` to use authentic GOV.UK Design System classes (`govuk-header`, `govuk-phase-banner`, `govuk-tag`, `govuk-main-wrapper`, `govuk-heading-l`, `govuk-heading-m`, `govuk-button`, `govuk-button--secondary`, `govuk-button--warning`, `govuk-input`, `govuk-select`, `govuk-label`, `govuk-table`, `govuk-notification-banner`, `govuk-footer`) while restoring the 3-column desktop grid (`>= 768px`) and `375x812` mobile single-column stack.
-3. Preserve all `en-GB`, `cy-GB`, and `gd-GB` translations, Active User Role permissions, SQL Server REST calls, and zero `@axe-core/playwright` WCAG 2.2 AA violations.
-4. Generate `specs/reviews/AB-1048-review-pack.md` with unquoted Markdown image links (`![Before](assets/AB-1048-before.png)`) showing the transformation from unstyled 1994 HTML to official GOV.UK styling.
+2. Refactor templates and styles across `app.html`, `builder.html`, `role-palette.html`, `workstream-board.html`, `cost-summary.html`, `estimates.html`, and `rate-card.html` to use authentic GOV.UK Design System classes while restoring the 3-column desktop layout (`max-width: 1400px`, full-width columns with zero excessive side margins).
+3. Style child components (`role-palette`, `workstream-board`, `cost-summary`) with crisp white cards, borders, padding, and spacing so text never collides (ensuring 'Junior Dev £450.00/day' and 'Subtotal £0.00' labels and GBP figures are cleanly separated using `display: flex; justify-content: space-between; align-items: center; gap: 1rem;`).
+4. Arrange the 4 workstreams (Discovery, Alpha, Beta, Live) into a 2x2 grid on desktop (`>= 900px`) with visible dashed drop-zone borders (`2px dashed #1d70b8`).
+5. Style all primary buttons (Save Estimate, + Add) in GOV.UK green (`#00703C`) and secondary buttons (New Estimate) in GOV.UK grey (`#F3F2F1`) with proper padding and borders.
+6. Preserve all `en-GB`, `cy-GB`, and `gd-GB` translations, Active User Role permissions, SQL Server REST calls, and zero `@axe-core/playwright` WCAG 2.2 AA violations.
+7. Generate `specs/reviews/AB-1048-review-pack.md` with unquoted Markdown image links (`![Before](assets/AB-1048-before.png)` and `![After](assets/AB-1048-after.png)`).
```

## 2. Architectural & Blast-Radius Impact
- **Git Diff Stat**:
  `25 files changed, 870 insertions(+), 126 deletions(-)`
- **Untouched Projects**:
  - `src/Pricing.Domain` (Pure C# domain models and calculator - untouched)
  - `src/Pricing.Application` (Use-case services and DTOs - untouched)
  - `src/Pricing.Infrastructure` (EF Core DB context - untouched)
  - `src/Pricing.Api` (ASP.NET Core controllers - untouched)
  - `tests/Pricing.Tests` (C# unit tests - untouched & passing)

## 3. Per-Project Breakdown
- **`src/client` (Angular SPA)**:
  - `src/client/angular.json`: Loaded official `govuk-frontend` CSS bundle.
  - `src/client/src/styles.scss`: Added global GDS layout rules, 3-column grid (`max-width: 1400px`), crisp white card styling, workstream 2x2 desktop grid (`>= 900px`) with dashed drop-zone borders, flex `space-between` alignment for role rates and summary rows (`Junior Dev £450.00/day`, `Subtotal £0.00`), and GOV.UK green (`#00703C`) / grey (`#F3F2F1`) button styles.
  - Component templates (`builder.html`, `role-palette.html`, `workstream-board.html`, `cost-summary.html`, `app.html`, `estimates.html`, `rate-card.html`): Configured with authentic GDS classes.
  - `src/client/e2e/estimator.spec.ts`: Added Playwright E2E verification test and before/after screenshot capture for AB-1048.

## 4. Standards Compliance Audit
- [PASS] **ANG-01 (Modern Angular)**: Standalone components, signals, strict TypeScript typing.
- [PASS] **ANG-02 (Reactive Accuracy)**: Synchronous reactive calculations.
- [PASS] **ANG-03 (Component Granularity)**: Decomposed builder panels with shared CSS tokens.
- [PASS] **UI-01 (GOV.UK Design System & Contrast)**: Authentic GDS colors (`#0B0C0C`, `#FFFFFF`, `#F3F2F1`, `#00703C`, `#1D70B8`), tabular nums.
- [PASS] **UI-02 (Dragging Movements)**: Keyboard/single-tap alternative buttons provided.
- [PASS] **UI-03 (Focus & Target Size)**: Visible `3px solid #FFDD00` focus outlines, `>= 24x24px` targets.
- [PASS] **UI-04 (Forms & Dynamic Status)**: Explicit labels, `aria-live` regions.
- [PASS] **UI-05 (Automated Accessibility & E2E Gate)**: `npm run build` and Playwright E2E axe scans pass with zero violations.
- [PASS] **UI-06 (Responsive Reflow)**: Clean reflow down to mobile viewports with zero horizontal overflow.
- [PASS] **UI-09 (GDS Service Chrome)**: Authentic header, phase banner, footer.
- [PASS] **UI-10 (Zero Hardcoded Lookup Data)**: Dynamic SQL Server REST data integration.
- [PASS] **UI-11 (Supplier Copyright & Attribution)**: Replaced stock Crown Copyright and Open Government Licence with localized internal tooling attribution (`GovTech Pricing Estimator — Internal Bid & Commercial Tooling` & `© 2026 GovTech Engineering`).

## 5. Visual Before & After
![Before](assets/AB-1048-before.png)
![After](assets/AB-1048-after.png)

## 6. Live Verification & Human Sign-Off Checklist
- [x] Run .NET backend build and unit tests (`dotnet build GovTechEstimator.slnx --warnaserror ; dotnet test tests/Pricing.Tests/Pricing.Tests.csproj`).
- [x] Run Angular build and Playwright E2E tests (`npm run build ; npm run test:e2e` inside `src/client`).
- [x] Verify zero WCAG 2.2 AA violations via axe-core.
- [x] Verify 3-column layout uses full width (`max-width: 1400px`) cleanly with no excessive side margins.
- [x] Verify child components have crisp white cards, borders, padding, and spacing with zero text collision (`Junior Dev £450.00/day` and `Subtotal £0.00` cleanly separated via `justify-content: space-between`).
- [x] Verify 4 workstreams (Discovery, Alpha, Beta, Live) arranged in 2x2 grid on desktop (`>= 900px`) with visible dashed drop-zone borders.
- [x] Verify primary buttons in GOV.UK green (`#00703C`) and secondary buttons in GOV.UK grey (`#F3F2F1`).
- [x] Verify footer displays localized internal tooling attribution (`GovTech Pricing Estimator — Internal Bid & Commercial Tooling` & `© 2026 GovTech Engineering`) across en-GB, cy-GB, and gd-GB per UI-11.
