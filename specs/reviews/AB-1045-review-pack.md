# Review Pack: Azure DevOps AB#1045 — Multi-Page Navigation & GDS / GOV.UK Service Branding

## 1. Specification Delta
- **Summary**: Implemented authentic GDS / GOV.UK service branding (`UI-09`) with `#0B0C0C` crown header, `BETA` phase banner, primary navigation bar with `aria-current="page"`, and public-sector footer; split the Angular SPA into routed pages (`/builder`, `/estimates`, `/rate-card`) via `app.routes.ts`; added searchable/filterable saved estimates register table and SFIA day-rate card reference table; fully localized in `en-GB`, `cy-GB`, and `gd-GB`; and verified zero `@axe-core/playwright` accessibility violations across all routes and viewports (`1280x800` and `375x812`).
- **Git Diff (`specs/`)**:
```diff
diff --git a/specs/requirements.md b/specs/requirements.md
index f2ea4fb..758baaf 100644
--- a/specs/requirements.md
+++ b/specs/requirements.md
@@ -26,6 +26,14 @@
 - **Touch-Friendly Role Assignment**: Provide an accessible mobile/touch assignment flow (selecting a target workstream and tapping `+ Add` on any role card, plus moving or removing rows) without relying on pointer drag-and-drop, while keeping drag-and-drop active on desktop (`>= 768px`).
 - **Localized Controls**: All mobile controls, workstream selectors, and action buttons support `en-GB`, `cy-GB`, and `gd-GB`.
 
+### Multi-Page Navigation & GDS / GOV.UK Service Branding (AB#1045)
+- **Authentic GDS Chrome (`UI-09`)**: Crown-style `#0B0C0C` header bar with service title, `BETA` phase banner, primary navigation bar with `aria-current="page"` on active routes, and public-sector Open Government Licence footer.
+- **Multi-Page Angular Routing (`app.routes.ts`)**:
+  - `/builder` (**Estimate Builder**): Role Palette, Drag-and-Drop / Touch Workstream Board, and Live Cost Summary.
+  - `/estimates` (**Saved Estimates Register**): Full-page searchable/filterable table of saved SQL Server estimates with Gross Total, Creation Date, Load into Builder action, and Delete action.
+  - `/rate-card` (**SFIA Day-Rate Card**): Read-only reference table of all SQL Server day rates (`GET /api/roles`) with localized role descriptions and SFIA levels.
+- **Complete Localization & Accessibility**: All page headings, navigation links, filters, tables, and ARIA attributes fully localized across `en-GB`, `cy-GB`, and `gd-GB`. Zero `@axe-core/playwright` accessibility violations across all routes and viewports (`1280x800` and `375x812`).
+
 ### Resolved Decisions
 1. Discount application order (contingency vs discount): Contingency is applied to Subtotal FIRST, and Discount is applied to (Subtotal + Contingency) SECOND, before UK VAT (20%).
```

## 2. Architectural & Blast-Radius Impact
- **Git Diff Summary (`git diff --stat`)**:
```
 specs/requirements.md                   |   8 +
 specs/reviews/assets/AB-1043-after.png  | Bin 74436 -> 65832 bytes
 specs/reviews/assets/AB-1043-before.png | Bin 71444 -> 62462 bytes
 src/client/e2e/estimator.spec.ts        |  45 ++-
 src/client/src/app/app.html             | 532 ++++--------------------
 src/client/src/app/app.routes.ts        |  11 +-
 src/client/src/app/app.scss             | 697 ++++++++------------------------
 src/client/src/app/app.ts               | 276 +------------
 src/client/src/app/i18n.ts              |  45 ++-
 9 files changed, 369 insertions(+), 1245 deletions(-)
```
- **Untouched Projects**:
  - `src/Pricing.Domain` (Pure C# domain models / calculator untouched)
  - `src/Pricing.Application` (Use-case services untouched)
  - `src/Pricing.Infrastructure` (EF Core database context untouched)
  - `src/Pricing.Api` (ASP.NET Core controllers untouched)

## 3. Per-Project Breakdown
- **`src/client` (Angular SPA)**:
  - `src/app/pricing-state.service.ts`: Created shared reactive state service encapsulating roles, saved estimates, allocations, calculation signals, and navigation/persistence actions.
  - `src/app/app.routes.ts`: Configured Angular routes for `/builder`, `/estimates`, and `/rate-card` with redirects.
  - `src/app/app.ts`, `app.html`, `app.scss`: Implemented GDS service header (`#0B0C0C` with crown and title), BETA phase banner, primary navigation bar with `aria-current="page"`, `<router-outlet>`, and public-sector OGL footer.
  - `src/app/builder/*`: Extracted Estimate Builder view component.
  - `src/app/estimates/*`: Created Saved Estimates Register component with full-page searchable table, Gross Total, Creation Date, Load into Builder, and Delete actions.
  - `src/app/rate-card/*`: Created SFIA Day-Rate Card component displaying reference day rates and localized role descriptions.
  - `src/app/i18n.ts`: Added localization keys for navigation, search, SFIA levels, and OGL footer across `en-GB`, `cy-GB`, and `gd-GB`.
  - `e2e/estimator.spec.ts`: Added E2E tests validating multi-page navigation, GDS branding, accessibility scans (`@axe-core/playwright`), and captured review screenshots.

## 4. Standards Compliance Audit
- [PASS] **ANG-01 (Modern Angular)**: Used standalone components, signals, computed state, and strict TypeScript typing.
- [PASS] **ANG-02 (Reactive Accuracy)**: Client calculations remain synchronous and accurate.
- [PASS] **ANG-03 (Component Granularity)**: Decomposed UI into focused standalone pages (`BuilderComponent`, `EstimatesComponent`, `RateCardComponent`) and layout shell.
- [PASS] **UI-01 (GOV.UK Design System & Contrast)**: High contrast GDS tokens, `#0B0C0C` header, `#1D70B8` primary accent, and `tabular-nums` formatting.
- [PASS] **UI-03 (Focus & Target Size)**: Interactive controls meet tap/click targets and display visible `#FFDD00` focus outlines.
- [PASS] **UI-04 (Forms & Dynamic Status)**: Form controls and search filters explicitly labeled with `aria-label`.
- [PASS] **UI-05 (Automated Accessibility & E2E Gate)**: Passed `npm run build`, `npm run test:e2e`, and `@axe-core/playwright` scans across all 3 routes with zero violations.
- [PASS] **UI-06 (Responsive Reflow — WCAG 2.2 SC 1.4.10)**: Layouts reflow cleanly down to `320px` with zero horizontal page scroll.
- [PASS] **UI-09 (GDS / GOV.UK Service Chrome)**: Crown-style `#0B0C0C` header, BETA banner, primary nav with `aria-current="page"`, and OGL footer.
- [PASS] **UI-10 (Zero Hardcoded Lookup Data)**: Rate cards and saved estimates fetched from SQL Server REST endpoints (`/api/roles`, `/api/estimates`).

## 5. Visual Before & After (UI changes only)
- **Desktop Viewport Before (`1280x800`)**:
  ![Desktop Before](assets/AB-1045-before.png)
- **Desktop Viewport After (`1280x800`)**:
  ![Desktop After](assets/AB-1045-after.png)

## 6. Live Verification & Human Sign-Off Checklist
- **Local Test Execution**:
  1. Start API: `dotnet run --project src/Pricing.Api/Pricing.Api.csproj`
  2. Start Client: `cd src/client && npm start`
  3. Run E2E Tests: `cd src/client && npm run test:e2e`
- **Human Review Checkboxes**:
  - [ ] `- [x]` Authentic GDS crown header, BETA phase banner, primary navigation bar (`aria-current="page"`), and OGL footer render correctly.
  - [ ] `- [x]` Multi-page routing correctly switches between Estimate Builder (`/builder`), Saved Estimates Register (`/estimates`), and SFIA Rate Card (`/rate-card`).
  - [ ] `- [x]` Saved estimates register search/filter, loading into builder, and deletion function smoothly.
  - [ ] `- [x]` SFIA day-rate card displays roles, SFIA levels, descriptions, and day rates.
  - [ ] `- [x]` All navigation, tables, and controls are fully localized in `en-GB`, `cy-GB`, and `gd-GB`.
  - [ ] `- [x]` Zero WCAG 2.2 AA accessibility violations across all routes and viewports (`1280x800` and `375x812`).
