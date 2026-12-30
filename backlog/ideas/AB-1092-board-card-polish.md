# Defect: AB#1092 — Role Palette & Workstream Board Card Layout Polish
- **Priority**: P3 | **Sponsor**: Product Owner | **Status**: Ready (Defect)
- **Scope**: `src/client` (`builder.html`, `builder.css`, `e2e/ab-1092-board-card-polish.spec.ts`)
## Problem Description
In live review (`image_8toLQr.png`), two minor visual defects appear on the Estimate Builder cards:
1. A stray faint `11` text artifact renders beneath the `Discovery` dropdown on the left-hand Role Palette cards.
2. Inside the Workstream Board columns, the allocated role card's workstream `<select>` dropdown crowds the role title and red remove (`x`) button.
## Acceptance Criteria
1. Remove the stray `11` artifact from the Role Palette card template.
2. Clean up the allocated role card layout inside Workstream Board columns (stacking or aligning the role title, workstream move dropdown, Days input, and line total cleanly without horizontal crowding) and verify with Playwright visual comparison + zero axe-core violations.

