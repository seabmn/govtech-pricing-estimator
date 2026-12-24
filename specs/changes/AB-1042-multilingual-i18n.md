# Change Request: AB#1042 — Multilingual Interface (en-GB, cy-GB, gd-GB)

- **Work Item**: Azure DevOps Story `AB#1042`
- **Status**: Approved for Implementation
- **Scope**: Client Presentation Layer (`src/client`) + UI Accessibility (`UI-01`..`UI-05`)

## Functional Requirements
1. **Supported Locales**: The application must present its user interface in one of three UK official/national languages:
   - English (`en-GB`) — default on first visit
   - Welsh (`cy-GB` — Cymraeg)
   - Scottish Gaelic (`gd-GB` — Gàidhlig)
2. **Language Switcher & Persistence**: Users must be able to switch their preferred language from a visible, keyboard-accessible control in the UI, and their selection must persist across browser sessions in `localStorage`.
3. **Complete Visible Localization**: All user-facing headings, labels, navigation, buttons, workstream names, role names, summary labels, and status messages must render in the active language.
4. **Accessibility & Non-Visible Text (WCAG 2.2 AA)**: All non-visible accessibility attributes (`<html lang="...">`, `aria-label`, `alt` text, `placeholder` attributes, and screen-reader status announcements) must dynamically update to the active language.
5. **Currency Invariant**: All monetary values remain formatted in GBP (`£`) regardless of selected UK locale.

## Acceptance Criteria
- Switching between `en-GB`, `cy-GB`, and `gd-GB` updates visible UI text, `<html lang>`, and `aria-label` attributes immediately without losing current estimate allocations.
- Reloading the page restores the selected language from `localStorage`.
- Automated Playwright E2E tests verify language switching, persistence across reload, localized accessibility labels, and zero `@axe-core/playwright` WCAG 2.2 AA violations across locales.
