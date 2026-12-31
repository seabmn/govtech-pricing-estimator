# GovTech Commercial Pricing & Bid Estimator — Global Design System (`DESIGN-SYSTEM.md`)

## 1. Visual Tokens (`specs/design/_design-tokens.scss` & `components.css`)
- **Typography:** `'Inter', 'Segoe UI', system-ui, sans-serif` (`$gt-font-sans`); apply `.gt-num` (`tabular-nums`) on all currency, percentage, and day columns.
- **Colour System:** Header `#0B0C0C` (`4px solid #1D70B8` bottom rule), Canvas `#F4F6F9`, Card `#FFFFFF` (`1px solid #D0D7DE`, `8px` radius, `0 2px 8px rgba(11,12,12,0.06)`), Primary `#1D70B8` (hover `#003078`), Positive/CTA `#00703C` (hover `#005A30`), Secondary `#F3F2F1` (hover `#DBDAD9`), Warning `#F47738`, Destructive `#D4351C` (hover `#AA2A16`), Focus `#FFDD00` (`3px solid` outline).

## 2. Reusable Component Catalog (`components.css`)
| Category | CSS Classes | Rules & Mobile (`375px`) Behaviour |
|---|---|---|
| **Chrome & Logo** | `.gt-header`, `.gt-brand`, `.gt-burger`, `.gt-phase`, `.gt-nav`, `.gt-footer` | Custom geometric SVG logo mark; single `Active Role` & `Language` dropdowns in header; horizontal nav collapses to **`☰ Menu`** (`aria-expanded`) below `768px`. Never claim `Crown Copyright`. |
| **Buttons** | `.gt-btn`, `.gt-btn.primary`, `.gt-btn.secondary`, `.gt-btn.destructive` | Min height `40px`; explicit `:hover` and `3px solid #FFDD00` focus ring; `data-prevent-double-click="true"` on mutating actions. |
| **Forms & Pickers** | `.gt-field`, `.gt-field.error`, `.gt-input`, `.gt-select`, `.gt-multiselect`, `.gt-stepper` | Visible `<label class="gt-label" for="...">`; supports `<input type="date">` calendar picker, `<input type="time">` time picker, removable multi-select tag chips, and `-`/`+` numeric steppers (`38×38px`). |
| **Drag-and-Drop** | `.gt-drag-card`, `.gt-drop-zone`, `.gt-drop-zone.active` | Desktop hover lift (`translateY(-1px)`) + `2px dashed #1D70B8` active drop-zone highlight (`#EEF6FF`). Mobile replaces dragging with single-tap `Add / Move / Remove` selectors (`UI-02`). |
| **Feedback & Disclosure** | `.gt-banner` (`.success`, `.warning`, `.error`), `.gt-inset`, `details.gt-accordion`, `.gt-badge` | Dismissible inline banners (`role="alert"`, never `window.alert()`); left-aligned GDS inset callouts (`UI-16`); native accessible `<details>` accordions; `nowrap` status badges. |
| **Data & Metrics** | `.gt-kpi`, `.gt-bar`, `.gt-table`, `.gt-grid-4`, `.gt-grid-3`, `.gt-grid-2` | KPI metric cards + phase spend progress bars; tables collapse into stacked mobile cards below `768px`. |

## 3. Design System Escalation Rule (For Feature Specs & AI Builders)
- Every feature MUST assemble its UI from the components above without inventing ad-hoc CSS.
- If a new feature requires a component not listed here (e.g., modal dialog, chart, or multi-step wizard), the agent MUST emit **`[DESIGN SYSTEM CHANGE REQUIRED]`** so the component is added to `_design-tokens.scss`, `components.css`, `DESIGN-SYSTEM.md`, and `kitchen-sink.html` **before** implementation begins.

## 4. GDS Error Summary, Summary List & Pagination Recipes
- **Error Summary:** `<div class="gt-error-summary" role="alert" tabindex="-1"><h2>There is a problem</h2><ul><li><a href="#field-id">Exact inline error message</a></li></ul></div>` (must match inline `.gt-err-msg` text word-for-word).
- **Proportional Widths:** Add `.gt-w-5` (percentages/days), `.gt-w-10` (dates/codes), or `.gt-w-20` (titles) alongside `.gt-input`.
- **Summary List & Pagination:** Use `.gt-summary-list` / `.gt-summary-row` and `.gt-pagination` / `.gt-page-btn`.


## 5. Security-Trimming, File Upload & Export Recipes
- **Role Security-Trimming (.ro / UI-15):** Tag mutating buttons/uploads with .gt-mut and Commercial-Director-only nav/actions with .gt-comm-only. When BidViewer is active, hide .gt-mut/.gt-comm-only, disable inputs, and show .gt-inset read-only notice.
- **File Upload Dropzone (.gt-file-drop):** Supports both accessible <input type="file"> click and drag-and-drop with #CBE2FA active highlight and file-name confirmation badge.
- **Export Actions (.gt-export-bar):** Use .gt-btn.secondary with leading download glyph (&darr; Export CSV, &darr; Export Markdown)—never primary green CTA.


## 6. Extended Domain, AI Chat Co-Pilot & Governance Auditor Recipes
- **Radio & Checkbox Choice Cards (.gt-choice-group, .gt-choice-item):** For T&M vs. Fixed Price selection (AB-1053) and Commercial Assumptions (AB-1071).
- **AI Co-Pilot Chat Sidecar (AB-1084 — Local Rules / Gemini QA / Copilot Studio Prod):** .gt-sidecar containing .gt-chat-thread (.gt-chat-user, .gt-chat-ai, .gt-citation SharePoint/rule source pill), .gt-pill-action one-click mutation/audit pills, and .gt-chat-composer (hidden in .ro read-only mode).
- **AI Governance Audit Findings (AB-1054C):** .gt-audit-finding (amber warning) / .gt-audit-finding.pass (green passed) with left-aligned bulleted findings and spaced .gt-badge pills (UI-16).
- **Comparison Deltas, Stacked Bars, Timelines & Scorecards:** .gt-delta-pos/.gt-delta-neg (AB-1058), .gt-stacked-bar & .gt-timeline-row (AB-1096, AB-1063, AB-1080), and .gt-score-item.pass/.fail (AB-1077).

