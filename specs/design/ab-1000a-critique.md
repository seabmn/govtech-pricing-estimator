[REWORK REQUIRED]

The AB-1000A deliverable is incomplete and fails to meet several requirements specified in `specs/design/BRIEF-AB-1000A.md` and the standards in `.opencode/standards/angular-ui.md`.

### Identified Defects

1.  **Missing Deliverable (`ab-1000a-mobile.png`):** The required mobile mockup file was not found in the `specs/design/` directory.
2.  **Missing Desktop Drag-and-Drop & Mobile Single-Tap Controls (`UI-02`):**
    *   The `showcase.js` file only contains placeholders for drag-and-drop and mobile single-tap logic.
    *   The `showcase-shell.html` file is missing the `Move to` workstream dropdowns and the `-`/`+` day steppers required for mobile view.
3.  **Incomplete Functionality:** The implementation of the dual-mode builder is incomplete, lacking the necessary interactive elements described in the brief.

### Implementation Notes & Design Rationale
The current prototype correctly implements the basic shell and the Persona Switcher (`UI-15`), and uses the correct `\u00A3` encoding in JS. However, the core functionality required for AB-1000A (the interactive estimate builder) is missing, as is the mandated mobile mockup.
