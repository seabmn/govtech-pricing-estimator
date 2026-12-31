# Design Brief & Architectural UX Decisions (`specs/design/DESIGN-BRIEF.md`)

## 1. Service Identity & Domain Context
- **Service Name:** GovTech Commercial Pricing & Bid Estimator
- **Footer Attribution:** `GovTech Pricing Estimator — Internal Bid & Commercial Tooling | © 2026 GovTech Engineering`
- **Target Personas:** `CommercialDirector` (full authority), `DeliveryManager` (squad & <=10% discount), `BidViewer` (strict read-only assurance).
- **Locales:** `en-GB` (default), `cy-GB` (Cymraeg), `gd-GB` (Gàidhlig) with GBP (`£`) currency invariant.

## 2. Chosen Design Decisions & Rationale (What Won & Why)
| Decision Area | Chosen Pattern | Rationale (Why It Won) |
|---|---|---|
| **Navigation & Mobile Chrome** | `#0B0C0C` header (`4px solid #1D70B8`) with single `Active Role` & `Language` dropdowns; horizontal tabs on Desktop (`>=768px`) collapsing to **`☰ Menu`** (`aria-expanded`) on Mobile (`375px`). | Preserves full horizontal canvas on Desktop (unlike a 260px left sidebar) and eliminates horizontal scrollbar clipping on Mobile. |
| **Financial Visibility** | Top **4 KPI Metric Cards** (`Subtotal`, `Contingency`, `VAT`, `Gross Total`) + per-workstream **Spend Progress Bars** using `tabular-nums`. | Gives commercial leads immediate gross/net visibility without scrolling down the page. |
| **Dual-Mode Allocation (`UI-02`)** | **Desktop:** Two-stage Drag-and-Drop (`dragstart` illuminates all valid `.gt-drop-zone` targets and dims non-targets; `dragover` intensifies hovered zone). **Mobile (`375px`):** Drag handles hidden; single-tap target `<select>` + `+ Add`, `-`/`+` day steppers, and `Move to <select>`. | Avoids scroll-hijacking and off-screen drop targets on phones while keeping fast spatial manipulation on desktop. |
| **Surface & Elevation** | `#F4F6F9` canvas with `#FFFFFF` elevated cards (`8px` radius, `1px solid #D0D7DE`, subtle shadow) and `govuk-frontend` high-contrast actions (`#00703C` CTA, `#1D70B8` primary, `#FFDD00` focus ring). | Replaces dated 1994 wireframe black boxes with contemporary editorial clarity while maintaining WCAG 2.2 AA contrast. |

## 3. Explicitly Rejected Anti-Patterns (Graveyard — Do Not Revert)
- **NO Flat Spreadsheet Allocation Matrices:** Do not replace the Role Palette + 2×2 Workstream Board with an 8-column Excel-style table (fails mobile reflow and loses visual phase grouping).
- **NO Touch Drag-and-Drop on Mobile (`<768px`):** Do not require dragging on mobile viewports.
- **NO `Crown Copyright` or Official `GOV.UK` Crown Claims (`UI-06`):** Always use internal supplier service attribution.
- **NO `window.alert()`, `confirm()`, or `prompt()` (`UI-08`):** Always use dismissible inline `.gt-banner` alerts.
- **NO Duplicate Header Selectors:** Keep `Active Role` and `Language` selectors solely inside `.gt-header`.

## 4. Executable Token & Component References
- **Sass Tokens:** `specs/design/_design-tokens.scss`
- **Component CSS:** `specs/design/components.css`
- **Component Catalog & Escalation Rule:** `specs/design/DESIGN-SYSTEM.md`
- **Interactive Kitchen Sink:** `specs/design/kitchen-sink.html`

## 5. GDS Form Validation & Complex Layout Standards
- **Dual Error Reporting (Mandatory on 5+ Input Forms):** Always render BOTH a top **Error Summary** (`.gt-error-summary` with `role="alert"`, `tabindex="-1"`, and clickable `<a href="#field-id">` jump-links) AND matching **Inline Field Errors** (`.gt-field.error` + `.gt-err-msg` positioned *above* the input, below label/hint).
- **Logical Fieldsets & Proportional Input Sizing:** Group 5+ inputs using `<fieldset class="gt-fieldset">` + `<legend class="gt-legend">`, and size short numeric fields proportionally (`.gt-w-5`, `.gt-w-10`, `.gt-w-20`) rather than stretching every input 100% wide.
- **Summary Lists & Pagination:** Use `.gt-summary-list` (Key / Value / Change link) for assurance/lock reviews and `.gt-pagination` for registers exceeding 10 rows.


## 6. Role Security-Trimming, Trilingual Layout & File I/O Rules
- **Security-Trimming:** Navigation items and action buttons must security-trim dynamically when Active Role changes (BidViewer hides mutating actions and Commercial-Director-only tabs; DeliveryManager hides Publish Rate Card and Delete).
- **Trilingual Text Expansion (en-GB, cy-GB, gd-GB):** Welsh and Scottish Gaelic labels are ~15–25% longer than English; buttons and nav tabs must wrap or collapse cleanly without clipping.
- **File Upload & Export:** Use .gt-file-drop for CSV imports (AB-1078) and .gt-btn.secondary (↓ Export CSV / ↓ Export Markdown) for exports (AB-1055).


## 7. Live Angular Integration Lessons (Verified on master)
- **Container Alignment (1400px):** Top action bars (.builder-actions-bar) must align horizontally with the max-width: 1400px workspace container below rather than stretching edge-to-edge.
- **Inline Button & Select Reset:** Always override govuk-button default margin-bottom: 22px (margin-bottom: 0 !important; height: 36px; white-space: nowrap) and govuk-select width: 100% (lex: 1 1 auto; min-width: 0; width: auto) inside compact card action rows.
- **Read-Only Empty States:** When BidViewer is active, replace drag-and-drop hints (Drag roles here) with a dedicated read-only empty message (
oRolesAllocated).

