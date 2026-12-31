### AB#1053B — Commercial Model Toggle & Payment Milestones UI & E2E
* **Priority:** P1 | **Sponsor:** Bid Lead | **Status:** Ready | **Base Branch:** epic/AB-1052-commercial-core
* **Type:** frontend | **Needs AI Review:** true
* **Scope:** src/client, specs/reviews
* **Approved Mockup:** specs/mockups/wave1-commercial-margin.html (Variant B: Expandable Phase Accordions + Optional Payment Milestones Toggle + Grand Summary Footer)
#### Requirements
1. Render accessible `.gt-choice-group` radio cards for Time & Materials vs. Fixed Price + risk factor checkboxes + Optional Payment Milestones toggle in `/builder` (`en-GB`, `cy-GB`, `gd-GB`), reflowing cleanly at `375x812`.
2. Capture `src/client/e2e/ab-1053b-walkthrough.spec.ts` (`data-testid="e2e-caption"`, 2500ms holds, zero `@axe-core/playwright` violations) and write `specs/reviews/AB-1053B-review-pack.md`.
