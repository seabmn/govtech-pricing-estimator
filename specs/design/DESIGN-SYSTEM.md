# GovTech Commercial Pricing & Bid Estimator — Global Design System (`DESIGN-SYSTEM.md`)

## 1. Visual Foundation & Tokens (`specs/design/_design-tokens.scss`)
- **Typography:** `'Inter', 'Segoe UI', system-ui, sans-serif`; apply `font-variant-numeric: tabular-nums` to all GBP rates, days, percentages, and totals.
- **Surfaces & Elevation:** `#F4F6F9` canvas (`$gt-color-canvas`), `#FFFFFF` elevated cards (`8px` radius, `1px solid #D0D7DE`, subtle shadow — zero `1px solid black` wireframe outlines).
- **GDS Semantic Colours:** `#0B0C0C` header/ink, `#1D70B8` primary accent & active tabs, `#00703C` primary CTA (`Save Estimate`, `+ Add`), `#D4351C` destructive actions, `#FFDD00` `3px` focus ring.

## 2. Chrome, Navigation & Mobile Burger Pattern (`UI-05`, `UI-06`)
- **Service Header:** `#0B0C0C` bar with `#1D70B8` `4px` bottom border, geometric SVG mark, service title, and single `Active Role` + `Language` (`en-GB`, `cy-GB`, `gd-GB`) dropdowns. Never claim `GOV.UK` crown or `Crown Copyright`.
- **Responsive Navigation:** Horizontal tabs on Desktop (`>= 768px`); collapses into an accessible **`☰ Menu` toggle button** (`aria-expanded`) on Mobile (`< 768px`) with zero horizontal scrollbar.

## 3. Approved Remix Layout & Dual-Mode Controls (`UI-02`)
- **Top 4 KPI Cards:** `Subtotal`, `Contingency`, `VAT`, and `Gross Total` in a 4-column desktop grid (`1fr` stacked on mobile).
- **3-Column Builder (`270px` Palette | `1fr` 2×2 Workstream Grid | `300px` Commercial Parameters):**
  - Each Workstream card (`Discovery`, `Alpha`, `Beta`, `Live`) displays a **Phase badge**, **live spend progress bar (`£X (Y%)`)**, and `2px dashed #1D70B8` active drop-zone highlight.
  - **Desktop (`>= 768px`):** HTML5/CDK drag-and-drop from Role Palette into Workstreams.
  - **Mobile (`375px`):** Single-column `1fr` stacking; drag handles hidden and replaced with target workstream `<select>` + `+ Add`, `-`/`+` day steppers, `Move to <select>`, and `Remove`.
