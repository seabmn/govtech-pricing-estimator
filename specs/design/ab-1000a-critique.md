[REWORK REQUIRED]
# AB-1000A Human + UX Critic Remediation Checklist

Fix all 6 defects in `specs/design/showcase-shell.html`:
1. **Remove Duplicate Role & Language Dropdowns:** Keep ONLY the `Viewport: Desktop (1280px) | Mobile (375px)` toggle in `.preview-control-bar`. Keep ONLY ONE `Active Role` dropdown and ONE `Language` dropdown inside `.service-header`.
2. **Fix Literal `\u00A3` in HTML Markup:** Replace every literal `\u00A3` text string in HTML elements with proper GBP (`&pound;` in HTML markup, and Unicode `'\u00A3'` ONLY inside JavaScript string literals).
3. **Replace `alert()` With Inline GOV.UK Notification Banner (`UI-08`):** Remove all `alert(...)` calls (`Save Estimate & Lock`, `View`) and render an inline `.govuk-notification-banner` with a `Dismiss` button.
4. **Use All 7 Real Seeded SFIA Roles (`DbInitializer.cs`):** Populate `rolesData` and `/rate-card` with all 7 seeded roles: `Junior Dev (£450)`, `Senior Dev (£650)`, `Principal Architect (£850)`, `Delivery / Project Manager (£750)`, `UX Designer (£600)`, `QA Tester (£500)`, and `Business Analyst (£575)`.
5. **Add `Move to <select>` Dropdown on Assigned Cards (`UI-02`):** Add a `<select aria-label="Move to workstream">` dropdown on each assigned role card so mobile users can move roles across `Discovery`, `Alpha`, `Beta`, and `Live` without dragging.
6. **Include Implementation Notes & Design Rationale Section:** Add a clean left-aligned card at the bottom documenting the CSS tokens, `.mobile-view` breakpoints, and dual-mode drag/touch controls for the Builder Agent.
