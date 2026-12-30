# Brand, Domain & Visual Design Brief — Approved Remix (`specs/design/BRAND-BRIEF.md`)

## 1. Remix Direction (Human Product Owner Selection)
Combine the strongest elements of **Concept A** and **Concept B** while preserving the real domain interaction model:
- **Navigation & Header (Concept A + UI-06):** Full-width `#0B0C0C` service header titled **"GovTech Commercial Pricing & Bid Estimator"** (NEVER claim `GOV.UK` crown or `Crown Copyright`) with **Active User Role** (`CommercialDirector`, `DeliveryManager`, `BidViewer`) and **Language** (`en-GB`, `cy-GB`, `gd-GB`) dropdowns right in the header, plus top horizontal navigation tabs (`/builder`, `/estimates`, `/rate-card`, `/raci`).
- **Top KPI Strip (Concept B):** 4 elevated KPI metric cards across the top of `/builder` (`Subtotal`, `Contingency (15%)`, `VAT (20%)`, `Gross Total`) formatted with `font-variant-numeric: tabular-nums` and JavaScript `\u00A3` currency (NEVER literal `'&pound;'` in JS).
- **Dual-Mode Builder Interaction (`UI-02`):**
  - **Desktop (`1280px`):** 3-column layout (`280px` SFIA Role Palette with HTML5 draggable cards -> `1fr` 2×2 Workstream Drop-Zone Grid (`Discovery`, `Alpha`, `Beta`, `Live`) with **Delivery Phase badges** and `2px dashed #1D70B8` drop highlights -> `320px` Commercial Parameters & Cost Breakdown).
  - **Mobile (`.mobile-view` `375px`):** Every grid (`KPI strip`, `3-column builder`, `2×2 workstreams`, `header controls`, `RACI rows`) collapses to `grid-template-columns: 1fr` with zero horizontal clipping. Drag handles are hidden on mobile and replaced with single-tap controls (`target workstream <select>` + `+ Add`, `-`/`+` day steppers, `Move to <select>`, and `Remove`).
