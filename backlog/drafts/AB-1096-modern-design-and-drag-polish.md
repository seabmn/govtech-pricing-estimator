# AB#1096 — Modern GovTech Design, Drag-Target Affordances, Workstream Spend Bar & Motion Polish

**Refiner Status**: READY FOR PO APPROVAL

- **Priority**: P1 | **Sponsor**: Product Owner
- **Scope**: `src/client` (`styles.scss`, `builder/builder.scss`, `builder/workstream-board/workstream-board.html`, `e2e/ab-1096-walkthrough.spec.ts`)

## Requirements
1. **Modern Editorial Typography & Card Elevation**: Update global font stack in `styles.scss` to `'Inter', 'Segoe UI', -apple-system, sans-serif` (retaining `tabular-nums` for GBP columns, GDS WCAG 2.2 AA contrast). Update card styling: border `1px solid #d8dde0`, `border-radius: 8px`, `box-shadow: 0 2px 8px rgba(11, 12, 12, 0.06)`. Remove `1px solid black` outlines.
2. **Accessible Drag-and-Drop Affordances**: Style `@angular/cdk/drag-drop` elements: `.cdk-drag-preview` (shadow `0 5px 15px rgba(0,0,0,0.15)`), `.cdk-drag-placeholder` (dash `1px dashed #b1b4b6`), `.cdk-drop-list-receiving` (bg `#f0f6fc`, border `2px dashed #1d70b8`).
3. **Motion Polish (`prefers-reduced-motion`)**: Transitions `180ms` (hover/focus) gated by `@media (prefers-reduced-motion: no-preference)`.
4. **Workstream Spend Distribution Bar**: Horizontal stacked bar (Discovery, Alpha, Beta, Live) showing GBP proportions in the Live Cost Summary panel on `/builder`. Must support localization (`en-GB`, `cy-GB`, `gd-GB`) and be fully keyboard accessible.
5. **RBAC**: No permissions change required; polish applies globally.

## Behavioral Gherkin Scenarios

    Feature: Modern GovTech Visual Polish, Drag Affordances, and Workstream Spend Bar

      Scenario Outline: Estimate Builder renders modern card styling and live Workstream Spend Distribution bar
        Given an estimator allocates 10 Principal Architect days in Discovery and 20 Senior Dev days in Alpha
        And the active persona is "<Persona>"
        When viewing "/builder" in "<Locale>"
        Then the Live Cost Summary displays the stacked Workstream Spend Distribution bar
        And the Workstream Spend Distribution bar is accessible to screen readers
        And dragging a role card highlights target workstream drop zones with active visual feedback

        Examples:
          | Persona            | Locale |
          | BidViewer          | en-GB  |
          | DeliveryManager    | cy-GB  |
          | CommercialDirector | gd-GB  |

      Scenario: Empty estimate shows clean zero-state spend bar and zero axe-core violations
        Given a new empty estimate with £0.00 subtotal
        When viewing "/builder" in "en-GB"
        Then the spend bar renders its accessible empty state
        And @axe-core/playwright reports zero WCAG 2.2 AA violations

      Scenario: Mobile touch-assignment remains accessible without drag-and-drop
        Given the viewport is "375x812"
        When the estimator selects a role in the palette
        Then the drag-and-drop handles are hidden
        And the accessible "Add to Workstream" button is available for each workstream
        And assigning a role via the "Add to Workstream" button correctly updates the subtotal and spend bar

      Scenario: Unauthorized persona receives 403 when attempting to save restricted estimate
        Given the active persona is "BidViewer"
        When they attempt to save the estimate
        Then the response returns HTTP 403 Forbidden
        And the UI displays a GDS error notification banner

