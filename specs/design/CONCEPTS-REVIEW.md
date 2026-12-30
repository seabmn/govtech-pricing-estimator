# UX Critique & Concept Review (`specs/design/CONCEPTS-REVIEW.md`)

## 1. Overview of Concepts
Three interactive, 100% self-contained HTML prototypes have been developed under `specs/design/concepts/`:
- **Concept A (`concept-a.html`):** Tabbed GOV.UK Modern Portal style. Features horizontal top navigation tabs, clean card containers, and direct inline table editing with live calculation updates.
- **Concept B (`concept-b.html`):** Command Center / Split Panel & Metric Dashboards style. Features a 260px persistent sidebar navigation, top KPI summary cards for instant financial visibility, and compact data tables.
- **Concept C (`concept-c.html`):** Workflow Wizard & Card Grid style. Features a progressive step-by-step wizard header, guided estimation progression, and structured card layouts.

---

## 2. Evaluation Against Technical & Accessibility Requirements

| Criteria | Concept A | Concept B | Concept C |
| :--- | :--- | :--- | :--- |
| **Viewport Toggle (1280px / 375px)** | Fully responsive frame toggle with zero horizontal overflow | Fully responsive frame toggle with zero horizontal overflow | Fully responsive frame toggle with zero horizontal overflow |
| **Persona Switcher (Commercial Director, Delivery Manager, Bid Viewer)** | Instant DOM re-rendering; hides mutating buttons and displays `govuk-inset-text` banner | Instant DOM re-rendering; hides mutating buttons and displays `govuk-inset-text` banner | Instant DOM re-rendering; hides mutating buttons and displays `govuk-inset-text` banner |
| **4 Screens Populated with Realistic Data** | Complete (Builder, Estimates, Rate Card, RACI Matrix) | Complete (Builder, Estimates, Rate Card, RACI Matrix) | Complete (Builder, Estimates, Rate Card, RACI Matrix) |
| **WCAG 2.2 AA Contrast & Focus Rings** | Pass (`#FFDD00` 3px focus rings, >= 4.5:1 contrast) | Pass (`#FFDD00` 3px focus rings, >= 4.5:1 contrast) | Pass (`#FFDD00` 3px focus rings, >= 4.5:1 contrast) |
| **Tabular Numerics (`tabular-nums`)** | Implemented on all GBP currencies and day sums | Implemented on all GBP currencies and day sums | Implemented on all GBP currencies and day sums |

---

## 3. Detailed UX Critique & Trade-offs

### Concept A: Tabbed GOV.UK Modern Portal
- **Strengths:** Closest fidelity to standard GOV.UK service patterns used across G-Cloud and DOS portals. Users familiar with GOV.UK find the horizontal tab navigation intuitive and low-friction.
- **Weaknesses:** In very dense enterprise bids with many workstreams, horizontal tabs can feel constrained on smaller desktop viewports.

### Concept B: Command Center Dashboard
- **Strengths:** Excellent for commercial directors and delivery managers who need constant visibility into high-level financial KPIs (Subtotal, Contingency, VAT, Gross Total) via top metric cards. The persistent sidebar keeps navigation immediate.
- **Weaknesses:** The sidebar consumes horizontal screen real estate, which makes narrow desktop viewports feel slightly compressed compared to top-nav layouts.

### Concept C: Workflow Wizard & Card Grid
- **Strengths:** Highly effective for junior bidders or multi-stage bids that benefit from a structured, step-by-step wizard sequence (1. Builder -> 2. Estimates -> 3. Rate Card -> 4. RACI).
- **Weaknesses:** Less flexible for experienced commercial directors who prefer non-linear jumping between rate cards, estimates, and RACI matrices without completing a linear wizard.

---

## 4. Final Recommendation & Blueprint Selection
**Concept A (Tabbed GOV.UK Modern Portal)** combined with **Concept B’s KPI Metric Summary Cards** is recommended as the primary architectural blueprint for Angular implementation (`src/client/app/`). It balances standard GDS navigation patterns with immediate financial oversight, ensuring robust accessibility, strict role-based permission handling (`UI-15`), and precise decimal accuracy (`ANG-02`).
