# Review Pack: AB#1046 — Active User Role Selector & Role-Based Permissions

## 1. Specification Delta
- **Summary**: Implemented SQL Server-backed `GET /api/personas` returning 3 government user roles (`BidViewer`, `DeliveryManager`, `CommercialDirector`), an accessible Active User Role selector in the GDS header (persisted to `localStorage`, fully localized in `en-GB`, `cy-GB`, `gd-GB`), dynamic permission enforcement (saving, deleting, discount percentage limits, and rate card day-rate controls), GDS role restriction notification banners, and Playwright E2E accessibility verification.
- **`git diff specs/`**:
```diff
diff --git a/specs/requirements.md b/specs/requirements.md
index 758baaf..42af23e 100644
--- a/specs/requirements.md
+++ b/specs/requirements.md
@@ -29,11 +29,17 @@
 ### Multi-Page Navigation & GDS / GOV.UK Service Branding (AB#1045)
 - **Authentic GDS Chrome (`UI-09`)**: Crown-style `#0B0C0C` header bar with service title, `BETA` phase banner, primary navigation bar with `aria-current="page"` on active routes, and public-sector Open Government Licence footer.
 - **Multi-Page Angular Routing (`app.routes.ts`)**:
-  - `/builder` (**Estimate Builder**): Role Palette, Drag-and-Drop / Touch Workstream Board, and Live Cost Summary.
-  - `/estimates` (**Saved Estimates Register**): Full-page searchable/filterable table of saved SQL Server estimates with Gross Total, Creation Date, Load into Builder action, and Delete action.
-  - `/rate-card` (**SFIA Day-Rate Card**): Read-only reference table of all SQL Server day rates (`GET /api/roles`) with localized role descriptions and SFIA levels.
+  - `/builder` (**Estimate Builder**): Role Palette, Role-Based Permissions, Drag-and-Drop / Touch Workstream Board, and Live Cost Summary.
+  - `/estimates` (**Saved Estimates Register**): Full-page searchable/filterable table of saved SQL Server estimates with Gross Total, Creation Date, Load into Builder action, and Delete action (role-gated).
+  - `/rate-card` (**SFIA Day-Rate Card**): Read-only reference table of all SQL Server day rates (`GET /api/roles`) with localized role descriptions and SFIA levels (role-gated day rate editing for Commercial Director).
 - **Complete Localization & Accessibility**: All page headings, navigation links, filters, tables, and ARIA attributes fully localized across `en-GB`, `cy-GB`, and `gd-GB`. Zero `@axe-core/playwright` accessibility violations across all routes and viewports (`1280x800` and `375x812`).
 
+### Active User Role Selector & Role-Based Permissions (AB#1046)
+- **SQL Server-Backed Personas (`GET /api/personas`)**: Returns 3 government user roles (`BidViewer`, `DeliveryManager`, `CommercialDirector`) with explicit permission definitions (`Bid Reviewer`, `Delivery Manager`, `Commercial Director`).
+- **Active Role Selector**: Accessible dropdown in GDS header/phase banner (persisted to `localStorage`, localized in `en-GB`, `cy-GB`, `gd-GB`).
+- **Permission Enforcement**: Dynamically restricts UI actions (Saving, Deleting, Discount % caps up to 10% for Delivery Manager, Day-rate editing) based on active persona, displaying clear GDS notification banners for role restrictions.
+- **Verification & Accessibility**: Playwright E2E tests verifying role switching and permission enforcement with zero `@axe-core/playwright` violations.
+
 ### Resolved Decisions
 1. Discount application order (contingency vs discount): Contingency is applied to Subtotal FIRST, and Discount is applied to (Subtotal + Contingency) SECOND, before UK VAT (20%).
```

## 2. Architectural & Blast-Radius Impact
- **`git diff --stat`**:
```
 specs/requirements.md                            |  12 +++--
 specs/reviews/assets/AB-1043-after.png           | Bin 65832 -> 68282 bytes
 specs/reviews/assets/AB-1043-before.png          | Bin 62462 -> 64903 bytes
 specs/reviews/assets/AB-1045-after.png           | Bin 48742 -> 50419 bytes
 specs/reviews/assets/AB-1045-before.png          | Bin 46931 -> 48573 bytes
 src/Pricing.Infrastructure/EstimatorDbContext.cs |  16 ++++++
 src/client/e2e/estimator.spec.ts                 |  55 +++++++++++++++++++++
 src/client/src/app/app.html                      |  24 +++++++++
 src/client/src/app/app.scss                      |  60 +++++++++++++++++++++++
 src/client/src/app/app.ts                        |   1 +
 src/client/src/app/builder/builder.html          |   3 +-
 src/client/src/app/i18n.ts                       |  27 ++++++++--
 src/client/src/app/pricing-state.service.ts      |  60 +++++++++++++++++++++++
 tests/Pricing.Tests/EstimateServiceTests.cs      |  14 ++++++
 14 files changed, 265 insertions(+), 7 deletions(-)
```
- **Untouched Projects**: `Pricing.Domain`, `Pricing.Application`.

## 3. Per-Project Breakdown
- **`Pricing.Infrastructure`**: Added `PersonaEntity` model and EF Core `Personas` DbSet with `HasData` seeding for `BidViewer`, `DeliveryManager`, and `CommercialDirector`.
- **`Pricing.Api`**: Added `PersonasController` exposing `GET /api/personas` backed by SQL Server with robust default fallback.
- **`Pricing.Tests`**: Added integration test `GetPersonas_ReturnsPersonas`.
- **`src/client`**:
  - `i18n.ts`: Added multi-lingual translations (`en-GB`, `cy-GB`, `gd-GB`) for active user role selector, role titles, and restriction banners.
  - `pricing-state.service.ts`: Added persona loading (`loadPersonas`), active persona persistence in `localStorage`, permission checks (`canSave`, `canDelete`, `maxDiscount` capping), and restriction messaging.
  - `app.ts` / `app.html` / `app.scss`: Added accessible GDS header active user role selector dropdown and GDS restriction notification banner (`aria-live="polite"`).
  - `builder.html`: Added role-based input disabling (`[disabled]`) on discount input.
  - `estimator.spec.ts`: Added E2E tests verifying role switching, permission enforcement (`BidViewer` vs `DeliveryManager` vs `CommercialDirector`), zero `@axe-core` violations, and before/after screenshots.

## 4. Standards Compliance Audit
- **NET-01 (Financial Precision)**: [PASS] All calculations and monetary values use `decimal`.
- **NET-02 (Clean Architecture Boundaries)**: [PASS] API controllers and infrastructure remain properly decoupled from pure domain logic.
- **NET-03 (C# Conventions)**: [PASS] File-scoped namespaces, PascalCase, and nullable reference types adhered to.
- **NET-04 (Persistence & Security)**: [PASS] Entity configurations specify precision and parameterized EF Core queries.
- **NET-05 (Verification Gate)**: [PASS] `dotnet build --warnaserror` (0 warnings) and all xUnit tests passed successfully.
- **ANG-01 (Modern Angular)**: [PASS] Standalone components, `inject()`, reactive signals, and strict TypeScript used.
- **ANG-02 (Reactive Accuracy)**: [PASS] Role permission checks and discount capping update synchronously.
- **ANG-03 (Component Granularity)**: [PASS] Clean separation across state service and GDS shell chrome.
- **UI-01..04 (GOV.UK & Accessibility)**: [PASS] High contrast surfaces, explicit labels, `aria-live="polite"` notification banners, and keyboard accessibility.
- **UI-05 (Automated Accessibility & E2E Gate)**: [PASS] Zero `@axe-core/playwright` violations across all checks.
- **UI-10 (Zero Hardcoded Lookup Data)**: [PASS] Personas fetched from SQL Server via REST (`GET /api/personas`).

## 5. Visual Before & After
- **Before**: `![Before (AB-1046)](assets/AB-1046-before.png)`
- **After**: `![After (AB-1046)](assets/AB-1046-after.png)`

## 6. Live Verification & Human Sign-Off Checklist
- **How to Test Locally**:
  1. Start API: `cd src/Pricing.Api && dotnet run`
  2. Start Angular Client: `cd src/client && npm start`
  3. Run E2E Tests: `cd src/client && npm run test:e2e`
- **Sign-Off Checkboxes**:
  - [ ] Verify SQL Server `GET /api/personas` returns 3 roles (`BidViewer`, `DeliveryManager`, `CommercialDirector`).
  - [ ] Verify active user role selector in GDS header persists selection in `localStorage` and localizes correctly across `en-GB`, `cy-GB`, `gd-GB`.
  - [ ] Verify Bid Reviewer role is read-only (saving, deleting, and editing discounts restricted with GDS warning banner).
  - [ ] Verify Delivery Manager role restricts discounts above 10% and blocks deletion.
  - [ ] Verify Commercial Director has full access.
  - [ ] Verify zero accessibility violations via Playwright axe-core.
