# AB-1000B — Reusable GovTech Component Kitchen Sink
- **Input:** Read `specs/design/showcase-shell.html` to reuse its exact colour palette, fonts, card elevation, and `.mobile-view` responsive rules.
- **Output:** `specs/design/kitchen-sink.html` (100% self-contained offline prototype with `Desktop (1280px)` / `Mobile (375px)` toggle and `Active Persona` switcher).
- **Atomic Controls to Showcase (All with `<label for>`, `3px solid #FFDD00` focus rings, and `375px` mobile stacking):**
  1. **Buttons & Status Tags:** Primary (`#00703C`), Secondary (`#F3F2F1`), Destructive (`#D4351C`), Disabled/Saving state, plus `nowrap` status badges (`Approved`, `In Review`, `Draft`, `Locked (Immutable)`).
  2. **Form Inputs, Dropdowns & Date/Calendar Pickers:** Text input, `<select>` dropdown, GDS `<input type="date">` phase start/end calendar pickers, and mobile `-`/`+` numeric day steppers (`>= 44x44px` tap targets).
  3. **Callouts, Banners & Responsive Tables:** Left-aligned `govuk-inset-text` audit panel (`UI-16`), Success/Warning/Error notification banners with Dismiss button, and a Saved Estimates / Rate Card table that stacks cleanly into cards inside `.mobile-view` (`375px`).
