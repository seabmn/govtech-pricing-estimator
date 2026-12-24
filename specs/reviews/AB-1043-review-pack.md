# Review Pack: Azure DevOps AB#1043 — Mobile Responsive Layout & Touch Assignment

## 1. Specification Delta
- **Summary**: Implemented mobile responsiveness (`320px`–`767px`) stacking the 3-column layout into a single-column layout with zero horizontal overflow, touch-friendly role assignment (`+ Add` with target workstream selector and row move/remove controls without relying on pointer drag-and-drop), full localization (`en-GB`, `cy-GB`, `gd-GB`), and automated E2E and accessibility validation via Playwright and `@axe-core/playwright`.
- **Git Diff (`specs/`)**:
```diff
diff --git a/specs/requirements.md b/specs/requirements.md
index be27919..f2ea4fb 100644
--- a/specs/requirements.md
+++ b/specs/requirements.md
@@ -21,6 +21,11 @@
 - Complete Visible & Accessible Localization: All headings, labels, buttons, workstreams, roles, summary items, and non-visible accessibility attributes (`<html lang>`, `aria-label`) dynamically update.
 - Currency Invariant: All monetary values remain formatted in GBP (`£`).
 
+### Mobile Responsive Layout & Touch Assignment (AB#1043)
+- **Responsive Reflow (`320px`–`767px`)**: Collapse three-column desktop grid into a single-column stacked layout on mobile with zero horizontal overflow (`scrollWidth <= innerWidth`).
+- **Touch-Friendly Role Assignment**: Provide an accessible mobile/touch assignment flow (selecting a target workstream and tapping `+ Add` on any role card, plus moving or removing rows) without relying on pointer drag-and-drop, while keeping drag-and-drop active on desktop (`>= 768px`).
+- **Localized Controls**: All mobile controls, workstream selectors, and action buttons support `en-GB`, `cy-GB`, and `gd-GB`.
+
 ### Resolved Decisions
 1. Discount application order (contingency vs discount): Contingency is applied to Subtotal FIRST, and Discount is applied to (Subtotal + Contingency) SECOND, before UK VAT (20%).
```

## 2. Architectural & Blast-Radius Impact
- **Git Diff Summary (`git diff --stat`)**:
```
 specs/requirements.md            |   5 ++
 src/client/e2e/estimator.spec.ts |  43 +++++++++++++--
 src/client/src/app/app.html      |  78 ++++++++++++++++++++++++---
 src/client/src/app/app.scss      | 110 +++++++++++++++++++++++++++++++++++++++
 src/client/src/app/app.ts        |  22 ++++++++
 src/client/src/app/i18n.ts       |  18 +++++--
 6 files changed, 263 insertions(+), 13 deletions(-)
```
- **Untouched Projects**:
  - `src/Pricing.Domain` (Pure C# domain models / calculator untouched)
  - `src/Pricing.Application` (Use-case services untouched)
  - `src/Pricing.Infrastructure` (EF Core database context untouched)
  - `src/Pricing.Api` (ASP.NET Core controllers untouched)

## 3. Per-Project Breakdown
- **`src/client` (Angular SPA)**:
  - `src/app/i18n.ts`: Added localization keys for `add`, `addToWorkstream`, `moveToWorkstream`, and `selectTargetWorkstream` across `en-GB`, `cy-GB`, and `gd-GB`.
  - `src/app/app.ts`: Added touch target workstream tracking signals/methods (`selectedTargetWorkstreams`, `setTargetWorkstream`, `addRoleToSelectedWorkstream`, `moveAllocation`).
  - `src/app/app.html`: Added touch workstream selectors and `+ Add` buttons on role cards, and move dropdowns on allocation rows.
  - `src/app/app.scss`: Added media queries for mobile viewports (`max-width: 767px`) stacking layouts into a single column with zero horizontal overflow.
  - `e2e/estimator.spec.ts`: Added E2E tests verifying mobile reflow, touch assignment, move functionality, zero horizontal overflow, zero axe accessibility violations, and captured review screenshots.

## 4. Standards Compliance Audit
- [PASS] **ANG-01 (Modern Angular)**: Used standalone components, signals, computed state, and strict TypeScript typing.
- [PASS] **ANG-02 (Reactive Accuracy)**: Client calculations remain synchronous and accurate.
- [PASS] **ANG-03 (Component Granularity)**: Isolated styling and responsive tokens within standalone component.
- [PASS] **UI-01 (GOV.UK Design System & Contrast)**: High contrast UI tokens and accessible color palette adhered to.
- [PASS] **UI-02 (Dragging Movements — WCAG 2.2 SC 2.5.7)**: Provided robust single-pointer touch alternative (`+ Add` button with target workstream selector and row move selectors).
- [PASS] **UI-03 (Focus & Target Size)**: Interactive controls meet touch target standards and focus outlines.
- [PASS] **UI-04 (Forms & Dynamic Status)**: Form controls explicitly labeled with `aria-label` and `for` attributes.
- [PASS] **UI-05 (Automated Accessibility & E2E Gate)**: Passed `npm run build`, `npm run test:e2e`, and `@axe-core/playwright` scan with zero violations.
- [PASS] **UI-06 (Responsive Reflow — WCAG 2.2 SC 1.4.10)**: Layout reflows cleanly down to `320px` with zero horizontal page scroll.
- [PASS] **UI-07 (Mobile Touch & Drag-and-Drop Ergonomics)**: Touch gestures do not block vertical page scrolling; single-tap controls provided.
- [PASS] **UI-08 (Multi-Viewport E2E & Screenshot Gate)**: Visual Before/After artifacts captured for mobile viewport (`375x812`).

## 5. Visual Before & After (UI changes only)
- **Mobile Viewport Before (`375x812`)**:
  ![Mobile Before](assets/AB-1043-before.png)
- **Mobile Viewport After (`375x812`)**:
  ![Mobile After](assets/AB-1043-after.png)

## 6. Live Verification & Human Sign-Off Checklist
- **Local Test Execution**:
  1. Start API: `dotnet run --project src/Pricing.Api/Pricing.Api.csproj`
  2. Start Client: `cd src/client && npm start`
  3. Run E2E Tests: `cd src/client && npm run test:e2e`
- **Human Review Checkboxes**:
  - [ ] `- [x]` Mobile viewport (`375x812` down to `320px`) stacks layout into a single column with zero horizontal overflow.
  - [ ] `- [x]` Touch role assignment (`+ Add` with target workstream dropdown) successfully assigns roles without pointer drag-and-drop.
  - [ ] `- [x]` Allocation row move and delete controls function correctly on touch and desktop.
  - [ ] `- [x]` All mobile controls fully localized in English (`en-GB`), Welsh (`cy-GB`), and Scottish Gaelic (`gd-GB`).
  - [ ] `- [x]` Zero WCAG 2.2 AA accessibility violations across viewports.
