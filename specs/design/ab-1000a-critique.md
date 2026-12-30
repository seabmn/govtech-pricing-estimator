[REWORK REQUIRED]

### Defects Found

1.  **HTML Encoding (`UI-07`):** The `showcase-shell.html` file uses literal `\u00A3` in the KPI card `<span>` elements (`<span id="kpi-total">\u00A30</span>`). This is interpreted as a JavaScript escape sequence, not as the pound symbol, and will not render correctly in the browser. It must be `&pound;` in HTML.
2.  **Mobile Reflow (`UI-05`):** The `.mobile-view` CSS rule in `showcase.css` does not collapse the `.header-controls` element (which uses `display: flex`). At 375px, the labels and selects will cause horizontal overflow.
3.  **Missing Requirements (`UI-08`):**
    *   The `service-header` is missing the required "custom SVG geometric badge".
    *   The `showcase.css` is missing "color-tinted phase badges".

### Implementation Notes & Design Rationale
The core functionality of the estimate builder and drag-and-drop mechanics is implemented correctly. However, the UI must adhere strictly to the GDS standards and the specified design brief for correct rendering and accessibility.
