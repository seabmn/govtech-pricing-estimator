# AB#1096 — Modern GovTech Design, Drag-Target Affordances, Workstream Spend Bar & Motion Polish
- **Priority**: P1 | **Sponsor**: Product Owner | **Status**: Ready
- **Scope**: `src/client` (`styles.scss`, `app.scss`, `cost-summary.html`, `cost-summary.scss`, `e2e/ab-1096-walkthrough.spec.ts`)

## Requirements
1. **Modern Editorial Typography & Card Elevation**: Upgrade global font stack in `styles.scss` / `app.scss` to `'Inter', 'Segoe UI', -apple-system, BlinkMacSystemFont, Roboto, sans-serif` (retaining `tabular-nums` for GBP columns and full GDS WCAG 2.2 AA contrast), soften card borders (`1px solid #d8dde0`, `border-radius: 8px`, subtle `box-shadow: 0 2px 8px rgba(11, 12, 12, 0.06)`), and remove harsh `1px solid black` wireframe outlines.
2. **Clear Drag-and-Drop Target Affordances (`@angular/cdk/drag-drop`)**: Style `.cdk-drag-preview` (elevated lift shadow + slight scale), `.cdk-drag-placeholder` (soft dashed slot outline), and `.cdk-drop-list-dragging` / `.cdk-drop-list-receiving` (pulsing `#f0f6fc` tint + `2px dashed #1d70b8` border) so valid drop targets light up clearly when dragging roles across workstreams.
3. **Accessible Micro-Animations (`prefers-reduced-motion` Safe)**: Add smooth `180ms` hover/focus transitions on role cards, workstream drop zones, and notification banner entrance (`@keyframes`), gated behind `@media (prefers-reduced-motion: no-preference)`.
4. **Workstream Spend Distribution Bar**: Render an accessible stacked horizontal GBP spend bar (Discovery, Alpha, Beta, Live proportions with colour legend) inside the Live Cost Summary panel on `/builder`.

## Behavioral Gherkin Scenarios

    Feature: Modern GovTech Visual Polish, Drag Affordances, and Workstream Spend Bar

      Scenario: Estimate Builder renders modern card styling and live Workstream Spend Distribution bar
        Given an estimator allocates 10 Principal Architect days in Discovery and 20 Senior Dev days in Alpha
        When viewing "/builder" in "en-GB"
        Then the Live Cost Summary displays the stacked Workstream Spend Distribution bar reflecting Discovery and Alpha proportions
        And dragging a role card highlights target workstream drop zones with active visual feedback

      Scenario: Empty estimate shows clean zero-state spend bar and zero axe-core violations
        Given a new empty estimate with £0.00 subtotal
        Then the spend bar renders its accessible empty state and @axe-core/playwright reports zero WCAG 2.2 AA violations
