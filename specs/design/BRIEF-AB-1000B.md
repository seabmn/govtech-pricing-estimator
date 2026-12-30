# AB-1000B — Reusable GovTech Component Kitchen Sink
- **Input:** Reuse `specs/design/showcase.css` via `<link rel="stylesheet" href="showcase.css">` (do NOT duplicate the base stylesheet).
- **Output:** `specs/design/kitchen-sink.html` (~180 lines) showcasing atomic controls with `Desktop (1280px)` / `Mobile (375px)` toggle and `Active Persona` switcher:
  1. Buttons (`Primary #00703C`, `Secondary #F3F2F1`, `Destructive #D4351C`, disabled/saving) & `nowrap` Status Badges (`Approved`, `In Review`, `Draft`, `Locked (Immutable)`).
  2. Form Inputs, `<select>` Dropdowns, GDS `<input type="date">` phase calendar pickers, and Mobile `-`/`+` numeric day steppers.
  3. Left-aligned `govuk-inset-text` audit panel (`UI-16`), Success/Warning/Error inline notification banners with `Dismiss`, and a responsive table collapsing cleanly at `375px`.
