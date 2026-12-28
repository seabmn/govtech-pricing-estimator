# Standard: Angular & Public-Sector UI Practices (GOV.UK Design System + WCAG 2.2 AA)
- **ANG-01 (Modern Angular):** Use standalone components, inject(), reactive signal() and computed() state, and strict TypeScript typing (no any).
- **ANG-02 (Reactive Accuracy):** Client-side calculated totals MUST update synchronously on every input/change event and match backend domain calculations to the penny.
- **ANG-03 (Component Granularity):** Decompose distinct UI regions into focused standalone components with shared CSS tokens in styles.scss.
- **ANG-04 (Feature-Scoped E2E Specs):** Create a dedicated src/client/e2e/ab-xxxx-walkthrough.spec.ts file per story; never append new feature tests into e2e/estimator.spec.ts.
- **ANG-05 (Live Full-Stack E2E & 3-Outcome Coverage):** Every feature/defect walkthrough MUST assert (1) Valid/Populated success, (2) Empty/Warning state, and (3) Invalid/Forbidden error banner. Run Valid and Empty scenarios against the live .NET 10 + SQL Server 2025 API; use page.route() only to simulate 403/500 Error states.
- **UI-01 (GOV.UK Design System & Contrast):** Use high-contrast surfaces (#0B0C0C primary text/header, #FFFFFF cards, #F3F2F1 canvas, #1D70B8 primary accent, #00703C positive action, #D4351C destructive action) with minimum 4.5:1 contrast (WCAG SC 1.4.3) and font-variant-numeric: tabular-nums on numeric columns.
- **UI-02 (Dragging Movements - WCAG 2.2 SC 2.5.7):** Every pointer drag-and-drop interaction MUST provide an accessible single-pointer/keyboard button alternative (Add, Move, Remove).
- **UI-03 (Focus & Target Size - WCAG 2.2 SC 2.4.11, 2.4.13, 2.5.8):** Interactive controls MUST meet at least 24x24 CSS px (44x44px preferred), show a visible 3px solid #FFDD00 focus outline, and never be obscured by sticky headers.
- **UI-04 (Visible GDS Labels & Dynamic Status):** Every input, select, and textarea MUST have a visible, localized <label class="govuk-label" for="..."> across en-GB, cy-GB, and gd-GB; dynamic status regions MUST use role="alert" or aria-live="polite" without stealing focus.
- **UI-05 (Responsive Reflow - WCAG 2.2 SC 1.4.10):** Layouts MUST reflow cleanly down to 320px width with zero horizontal scrolling, stacking multi-column desktop layouts below 768px.
- **UI-06 (GDS Service Chrome & Attribution):** Render the #0B0C0C header bar with #1D70B8 bottom border, BETA phase banner, primary navigation (aria-current="page" on active route), and accurate supplier footer attribution (never claim Crown Copyright).
- **UI-07 (Zero Hardcoded Lookup Data):** Never hardcode rate cards, workstreams, or seed estimates; fetch all reference data from Pricing.Api REST endpoints.
- **UI-08 (No Blocking Browser Dialogs):** Never use window.alert(), window.confirm(), or window.prompt(); use inline govuk-notification-banner alerts.
- **UI-09 (GDS Action Feedback & Timeouts):** Mutating govuk-button elements MUST set data-prevent-double-click="true", disable while in flight, show localized progress text, clear prior banners on new actions, and enforce configurable HTTP timeouts.
- **UI-10 (Unified Captioned Walkthrough Video):** Record one continuous 1280x800 .webm walkthrough video (specs/reviews/videos/<id-lower>.webm) via --project=feature-walkthrough with burned-in step captions (data-testid="e2e-caption"), scrollIntoViewIfNeeded() on target panels, and 2500ms holds per step and top: 12px placement over the top header bar so neither player controls nor page content are obscured so human reviewers can read every caption clearly.


