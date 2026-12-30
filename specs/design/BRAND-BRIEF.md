# Brand, Domain & Visual Design Brief (`specs/design/BRAND-BRIEF.md`)

## 1. Domain & Target Users
- **Service Name:** GovTech Commercial Pricing & Bid Estimator
- **Domain:** UK Public Sector Digital Services (G-Cloud / DOS commercial bid pricing, SFIA day rates, workstream resource planning, and RACI governance).
- **Primary Users:**
  - `CommercialDirector` (Commercial Director — full rate-card publishing, delete, and unrestricted margin authority)
  - `DeliveryManager` (Delivery Manager — squad allocation, RACI governance, up to 10% discount)
  - `BidViewer` (Bid Reviewer — strict read-only assurance view, mutating controls hidden per `UI-15`)

## 2. Visual Direction & Accessibility Baseline
- **Accessibility & Trust:** WCAG 2.2 AA contrast (`>= 4.5:1`), visible `<label for="...">` associations, `3px solid #FFDD00` keyboard focus rings, and clean responsive stacking down to `375x812` mobile with zero horizontal overflow.
- **Look & Feel Goal:** Escape dated 1994 wireframe HTML (`1px solid black` boxes, raw Arial, centered bullets). Deliver a crisp, modern 2026 UK public-sector commercial SaaS aesthetic pairing modern sans-serif typography (`'Inter', 'Segoe UI', system-ui, sans-serif` with `font-variant-numeric: tabular-nums` on GBP figures), soft `#F6F8FA` canvas, `#FFFFFF` elevated cards (`8px` radius, `1px solid #D0D7DE`, subtle shadow), and authentic GOV.UK high-contrast accents (`#0B0C0C`, `#1D70B8`, `#00703C`, `#F47738`, `#D4351C`).

## 3. Realistic Sample Data & Interactive Screen Switcher (For Concepts A, B, and C)
Each concept HTML (`concept-a.html`, `concept-b.html`, `concept-c.html`) must work 100% offline in Chrome and include interactive tabs/toggles for:
1. **Viewport Toggle:** `Desktop (1280px)` vs. `Mobile (375px)` live preview frame.
2. **Persona Switcher:** `CommercialDirector` | `DeliveryManager` | `BidViewer` (dynamically hiding mutating buttons and showing a read-only `govuk-inset-text` banner).
3. **Screen Preview Tabs (Populated with Realistic Data):**
   - **Estimate Builder (`/builder`):** Title *"NHS Digital Discovery & Alpha Bid"*, Rate Card `v1.0`, 7 SFIA roles (`Junior Dev £450` to `Principal Architect £850`), 4 workstreams (`Discovery`, `Alpha`, `Beta`, `Live`), `Subtotal £107,500.00`, `Contingency (15%) £16,125.00`, `Net Total £123,625.00`, `VAT (20%) £24,725.00`, `Gross Total £148,350.00`.
   - **Saved Estimates (`/estimates`):** 3 realistic bids with `v1.0` tags, GBP totals, `Audit`, `Load into Builder`, and `Delete` actions.
   - **SFIA Rate Card (`/rate-card`):** `v1.0` with inline `Locked (Immutable)` badge (`white-space: nowrap`), all 7 SFIA roles, and `Publish New Version` button (hidden for non-Commercial Directors).
   - **RACI Matrix (`/raci`):** Estimate selector dropdown, 5 mandatory GDS deliverables (`Discovery Findings Report`, `DPIA & Security Accreditation`, `Alpha Prototype`, `Beta GDS Service Assessment`, `Live Service Transition`), `-- Select Role --` defaults, `Up`/`Down` reorder controls, and a left-aligned GDS Audit Results callout panel (`UI-16`).
4. **Builder Implementation Notes & Design Rationale:** Visible collapsible/bottom section explaining layout grid, spacing, border/shadow tokens, and drag-and-drop drop-zone states.
