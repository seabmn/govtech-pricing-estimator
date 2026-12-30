# AB-1000C — Design System Specification & Executable Sass Tokens (`_design-tokens.scss`)
- **Input:** Read `specs/design/showcase-shell.html` and `specs/design/kitchen-sink.html`.
- **Output:**
  1. `specs/design/DESIGN-SYSTEM.md`: Concise developer reference documenting every approved colour token, typography rule, spacing scale, button/tag/callout/calendar recipe, and Desktop vs. Mobile interaction rule.
  2. `specs/design/_design-tokens.scss`: Production-ready SCSS variables (`$gt-color-*`, `$gt-radius-card`, `$gt-shadow-card`, `$gt-font-sans`) and `@mixin` helpers (`gt-card`, `gt-focus-ring`, `gt-tabular-nums`) ready to import into Angular `styles.scss`.
