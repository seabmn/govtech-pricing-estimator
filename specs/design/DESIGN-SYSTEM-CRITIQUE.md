[REWORK REQUIRED]

# GovTech Design System & Component Library — Audit & Critique

## 1. Executive Summary & Verdict
- **Verdict:** `[REWORK REQUIRED]`
- **Audit Scope:** `specs/design/DESIGN-BRIEF.md`, `specs/design/DESIGN-SYSTEM.md`, `specs/design/_design-tokens.scss`, `specs/design/components.css`, `specs/design/kitchen-sink.html`, `kitchen-sink-desktop.png`, `kitchen-sink-mobile.png`, `.opencode/standards/angular-ui.md`, and upcoming backlog stories (AB-1052 through AB-1084).
- **Primary Reasons for Rework:** 
  1. **Mobile Reflow Failures (`UI-05`):** Multi-column `.gt-grid-2` layouts and `.gt-table` elements fail to collapse into single-column stacked card layouts inside the `.mobile-view` (`375px`) container, as evidenced in `kitchen-sink-mobile.png`.
  2. **JavaScript Currency Encoding Bug:** Literal HTML entities (`&pound;`) are used inside JavaScript `innerText`/`textContent` string assignments (e.g., `sendChat` function), rendering raw text `&pound;28,000.00` instead of Unicode symbol `£` (`\u00A3`).
  3. **Mobile Interaction Deficits (`UI-02`):** Desktop drag-and-drop role cards lack equivalent explicit single-tap touch alternatives (`+ Add to Discovery`, workstream selector dropdown) in the mobile viewport layout.

---

## 2. Visual & Rendered Mobile Reflow Defect Audit (`UI-05` & `UI-16`)
- **Defect 2.1 (Multi-Column Grids at 375px):** In `specs/design/kitchen-sink-mobile.png`, Section 3 ("Form Inputs") and Section 4 ("File Upload & Export") maintain multi-column grid positioning (`.gt-grid-2`) instead of stacking vertically into 100% width single columns. This causes cramped horizontal spacing and violates WCAG 2.2 SC 1.4.10 (Reflow).
- **Defect 2.2 (Table Overflow):** The SFIA Role table in Section 4 renders with fixed column headers side-by-side rather than transforming into responsive stacked card rows (`display: block` with data labels) on screens below 768px.
- **Required Fix:** Update `components.css` media queries (`@media (max-width: 767.98px)`) to force all `.gt-grid-2`, `.gt-grid-3`, `.gt-grid-4` grids and `.gt-table` elements to collapse to `display: flex; flex-direction: column; width: 100%;` with stacked card wrappers.

---

## 3. Encoding & JavaScript Currency Bug Audit
- **Defect 3.1 (Literal `&pound;` in JS Strings):** Line 188 of `kitchen-sink.html` contains:
  `t.insertAdjacentHTML("beforeend", \`<div class="gt-chat-user">\${txt}</div><div class="gt-chat-ai">... (&pound;28,000.00 Net)...</div>\`)`
  When executed via browser innerHTML/textContent injection, this outputs literal text `&pound;28,000.00` rather than the currency symbol `£`.
- **Required Fix:** Replace all literal HTML entity references (`&pound;`) within JavaScript string literals with Unicode escape sequences (`\u00A3`) or direct UTF-8 characters (`£`).

---

## 4. Desktop Drag-and-Drop & Mobile Single-Tap Control Audit (`UI-02`)
- **Audit Findings:** While `DESIGN-SYSTEM.md` specifies that mobile view replaces dragging with single-tap `Add / Move / Remove` controls, `kitchen-sink.html` Section 4 only renders a generic draggable card and drop zone without inline single-tap action buttons (`+ Add to Discovery`, `Move to Alpha`, `Remove`) for touch users.
- **Required Fix:** Implement responsive conditional rendering or CSS visibility classes `.gt-desktop-only` and `.gt-mobile-only` to display explicit single-tap action controls (`govuk-button` elements) on mobile viewports.

---

## 5. Accessibility, GDS Contrast & Role-Security Trim Audit (`UI-01`, `UI-03`, `UI-15`)
- **Colour & Contrast (`UI-01`):** Canvas (`#F4F6F9`), cards (`#FFFFFF`), primary text (`#0B0C0C`), primary accent (`#1D70B8`), positive (`#00703C`), and destructive (`#D4351C`) meet WCAG 2.2 AA 4.5:1 contrast ratios.
- **Focus Outlines (`UI-03`):** Ensure all interactive elements declare a visible `3px solid #FFDD00` focus outline on `:focus`.
- **Role Security-Trimming (`UI-15`):** `BidReviewer` (read-only persona) correctly triggers `.ro` class hiding mutating buttons (`.gt-mut`) and disabling form fields, backed by the GDS inset notice (`roBanner`). However, ensure `Discard changes` button is explicitly available for restoring state without `window.confirm()`.

---

## 6. Suitability Improvements & Gap Analysis for Upcoming Backlog Stories
To ensure seamless execution of upcoming stories without ad-hoc CSS modifications (Design System Escalation Rule), the design system and component library require the following additions:

- **AB-1052 (SFIA Rate Card Admin & Versioning):** Add `.gt-rate-card-table` with `.gt-num` tabular alignment and `.gt-version-badge` component variants in `components.css`.
- **AB-1053 (Commercial Models - T&M vs. Fixed Price Choice Cards):** Standardize `.gt-choice-group` and `.gt-choice-item` with keyboard-accessible radio focus states and responsive padding.
- **AB-1054 / AB-1054C (AI Governance Audit & RACI Assurance):** Provide explicit CSS classes for `.gt-audit-finding.pass` (green background `#e8f5e9` with left border `#00703C`) and `.gt-audit-finding.warn` (amber background `#fff3e0` with left border `#f47738`).
- **AB-1055 (Discretionary Discount & Margin Threshold Alerts):** Ensure error summary component (`.gt-error-summary`) includes accessible `#err-title` and explicit fragment anchor links (`href="#fDisc"`) matching inline `.gt-err-msg` wording word-for-word.
- **AB-1058 (Comparison Deltas & Scenario Variance):** Add `.gt-delta-pos` (green text/badge) and `.gt-delta-neg` (red text/badge) for pricing delta comparisons.
- **AB-1063 & AB-1080 (Timelines, Phase Breakdowns & Stacked Phase Spend Bars):** Formalize `.gt-stacked-bar` and `.gt-timeline-row` components with ARIA role attributes and tooltip support.
- **AB-1077 (Scorecards & Compliance Gates):** Standardize `.gt-score-item.pass` / `.fail` rows with left-aligned title prose and right-aligned badge pills.
- **AB-1078 (Summary Lists & Pagination):** Implement `.gt-summary-list`, `.gt-summary-row`, `.gt-summary-key`, `.gt-summary-val`, and `.gt-pagination` / `.gt-page-btn` styles for multi-step bid reviews.
- **AB-1084 (AI Co-Pilot Chat Sidecar):** Standardize `.gt-sidecar`, `.gt-chat-thread`, `.gt-chat-user`, `.gt-chat-ai`, `.gt-citation` pill, and `.gt-pill-action` one-click mutation pills.

---

## 7. Implementation Notes & Design Rationale
- **Design Rationale:** GDS compliance requires absolute consistency across English (`en-GB`), Welsh (`cy-GB`), and Scottish Gaelic (`gd-GB`) localisations, as demonstrated in the kitchen sink language switcher.
- **Accessibility Guarantee:** All interactive components must adhere to WCAG 2.2 Success Criteria 2.4.11 (Focus Appearance), 2.5.8 (Target Size), and 2.5.7 (Dragging Movements).
