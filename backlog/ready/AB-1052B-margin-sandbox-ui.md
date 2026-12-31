### AB#1052B — Blended Rate & Margin Sandbox UI, Role Swap & E2E
* **Priority:** P1 | **Sponsor:** Commercial Director | **Status:** Ready | **Base Branch:** epic/AB-1052-commercial-core
* **Type:** frontend | **Needs AI Review:** true
* **Scope:** src/client, specs/reviews
* **Approved Mockup:** specs/mockups/wave1-commercial-margin.html (Variant B: Expandable Phase Accordions + Grand Summary Footer)
#### Requirements
1. Render interactive Blended Rate & Margin Sandbox on `/builder` showing live Internal Cost, Sell Revenue, Gross Margin (amount and %), amber/red GOV.UK warning banner when margin < 25.00%, and one-click "Simulate Swap (Senior -> Junior)" button.
2. Support full trilingual localization (`en-GB`, `cy-GB`, `gd-GB`), role security-trimming (`.ro` read-only for `BidViewer`), and responsive reflow at `375x812` without horizontal overflow.
3. Capture `src/client/e2e/ab-1052b-walkthrough.spec.ts` (`data-testid="e2e-caption"`, 2500ms holds, zero `@axe-core/playwright` violations) and write `specs/reviews/AB-1052B-review-pack.md`.
