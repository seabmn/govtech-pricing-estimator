# Feature UI Mockup Decisions & Rejected Anti-Patterns Log

## Wave 1: Commercial Engagement Model (`AB-1053`) & Margin Sandbox (`AB-1052`)
- **Mockup File:** `specs/mockups/wave1-commercial-margin.html`
- **Chosen Concept:** **Variant B — Expandable Phase Accordions + Optional Payment Milestones Toggle + Grand Summary Footer**
  - *Why Chosen:* Breaks down Base Sell, Risk Contingency, Net Revenue, Internal Supplier Cost, and Gross Margin (`25.00%` target threshold) per phase (`Discovery`, `Alpha`, `Beta`, `Live`) with an optional **Payment Milestones** schedule (`Enable Payment Milestones` toggle — disabled/optional on Time & Materials estimates billed monthly in arrears) and a dark high-contrast Grand Summary bar at the bottom.
  - *Rejected Variants:*
    - **Variant A (Compact Sidebar Only):** Lacked phase-level margin and milestone visibility when inspecting multi-phase bids.
    - **Variant C (Separate Full-Page Matrix Only):** Separated commercial adjustments too far from the live squad breakdown.

## Wave 2: Multi-Role RACI Matrix (`AB-1054A..D` & `AB-1093`) & AI Governance Auditor
- **Mockup File:** `specs/mockups/wave2-raci-auditor.html`
- **Chosen Concept:** **Concept 2 — Compact RACI Ledger + Single Top Assignment Bar + Live AI Governance Auditor**
  - *Why Chosen:* Eliminates the "28-dropdown clutter" of per-cell dropdowns and preserves full role names (`Delivery / Project Manager`, `Principal Architect`) without horizontal truncation across both `1280px` Desktop and `375px` Mobile. Uses color-coded `R` (`1..*`), `A` (`1..1`), `C` (`0..*`), `I` (`0..*`) chips populated dynamically from `GET /api/roles`.
  - *Rejected Concepts & Anti-Patterns:*
    - **Per-Column Multi-Dropdown Table / Cards (Early Draft):** Too many simultaneous dropdowns on screen; vertical misalignment when pill counts differed across columns.
    - **Concept 1 (True Deliverables x Roles Toggle Grid):** On `375px` mobile, hiding `<thead>` left stacked `R/A/C/I` buttons without visible column role labels.
    - **Concept 3 (Expandable Deliverable Pill Cards):** Right-aligned summary pills collided with deliverable headings on `375px` mobile.
    - **"Bulk-Fill Empty Accountable (A)" Button:** Explicitly rejected as a governance anti-pattern that encourages rubber-stamping instead of deliberate single-owner accountability.

## Wave 3: Bid Comparison (`AB-1058`), Assurance Scorecard (`AB-1077`) & AI Bid Co-Pilot (`AB-1084`)
- **Mockup Files:** `specs/mockups/wave3-compare-assure-copilot.html` & `specs/mockups/ab1084-copilot-variants.html`
- **Chosen Concepts:**
  - **`/compare` (`AB-1058`):** Side-by-side Option A vs. Option B variance table with `.gt-delta-pos` / `.gt-delta-neg` badges, `Option A:` / `Option B:` mobile prefixes, and a summary **Assurance Readiness** row (`6/8 Passed` vs `8/8 Ready`).
  - **`/assure` (`AB-1077`):** 8-rule readiness scorecard with `.gt-score-item.pass`/`.fail` rows and direct `Fix in /raci ->` / `Fix in Co-Pilot ->` action links.
  - **`AI Bid Co-Pilot` (`AB-1084`):** **Variant B (Global Toggleable Slide-Over Drawer triggered by header `Ask Bid Co-Pilot` button) + Variant C's `Matched Archive Sources` collapsible panel** grounded on the 40-document synthetic historical corpus (`samples/historical-bids/` + `samples/lessons-learned/`) and `docs/copilot-studio/BID-COPILOT-AGENT-SPEC.md`.
  - *Rejected Variants:*
    - **Variant A (Persistent 4th Column on `/builder`):** Cramps the 3-column `/builder` workspace (`Role Palette` + `2x2 Workstreams` + `Cost Summary`) on `1280px` laptop viewports.
