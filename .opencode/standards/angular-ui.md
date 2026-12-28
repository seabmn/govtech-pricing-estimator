ï»¿# Standard: Angular & Public-Sector UI Practices (Angular Style Guide + GOV.UK / WCAG 2.2 AA)
- **ANG-01 (Modern Angular):** Use standalone components, `inject()`, reactive signals/computed state, and strict TypeScript typing (no `any`).
- **ANG-02 (Reactive Accuracy):** Client-side calculated totals MUST update synchronously on every input/change event and match backend domain calculations to the penny.
- **ANG-03 (Component Granularity):** Decompose distinct UI regions into focused standalone components with shared CSS tokens in `styles.scss` so visual/accessibility changes stay isolated.
- **UI-01 (GOV.UK Design System & Contrast):** Use high-contrast surfaces (`#0B0C0C` primary text/header, `#FFFFFF` cards, `#F3F2F1` canvas, `#1D70B8` primary accent, `#00703C` positive action, `#D4351C` destructive action) with minimum `4.5:1` text contrast (WCAG SC 1.4.3) and `font-variant-numeric: tabular-nums` on numeric/currency columns.
- **UI-02 (Dragging Movements â€” WCAG 2.2 SC 2.5.7):** Any pointer drag-and-drop interaction MUST provide an accessible single-pointer/keyboard button alternative (such as an explicit Add, Move, or Remove button).
- **UI-03 (Focus & Target Size â€” WCAG 2.2 SC 2.4.11, 2.4.13, 2.5.8):** Interactive controls MUST meet at least `24x24 CSS px` (`44x44px` preferred), display a visible `3px solid #FFDD00` focus outline, and never be obscured by sticky headers or panels (`scroll-padding-top`).
- **UI-04 (Forms & Dynamic Status â€” WCAG SC 1.3.1, 4.1.2, 4.1.3):** Every form control MUST have an explicit `<label>` or `aria-label`, icon-only buttons MUST have descriptive `aria-label` text, and dynamically updated summary or status regions MUST use `aria-live="polite"` without stealing focus.
- **UI-05 (Automated Accessibility & E2E Gate):** UI changes MUST pass `npm run build` and Playwright E2E tests including an `@axe-core/playwright` scan (`wcag2a`, `wcag2aa`, `wcag21a`, `wcag21aa`, `wcag22aa`) with zero violations.
- **UI-06 (Responsive Reflow â€” WCAG 2.2 SC 1.4.10):** Layouts MUST reflow cleanly down to `320px` CSS width with zero horizontal page scrolling (`document.documentElement.scrollWidth <= window.innerWidth`), stacking multi-column desktop layouts into a single column below `768px`.
- **UI-07 (Mobile Touch & Drag-and-Drop Ergonomics):** On touch/mobile viewports (`< 768px`), drag-and-drop gestures MUST NOT block vertical page scrolling; users MUST be able to assign/move items via single-tap buttons or selectors (`>= 44x44px` touch targets with `>= 8px` gap).
- **UI-08 (Multi-Viewport E2E & Screenshot Gate):** Visual Before/After review artifacts and Playwright E2E checks MUST cover both Desktop (`1280x800`) and Mobile (`375x812`) viewports.
- **UI-09 (GDS / GOV.UK Service Chrome):** Render an authentic UK public-sector service layout: full-width `#0B0C0C` header bar with `#1D70B8` bottom border, `BETA` phase banner (`#F3F2F1` with `#1D70B8` tag), primary navigation bar (`>= 44px` tap height, `aria-current="page"` on active route), and a `#F3F2F1` Open Government Licence-style footer.
- **UI-10 (Zero Hardcoded Lookup Data):** Angular components and services MUST NEVER hardcode rate cards, workstream lists, or seed estimates; all reference data must be fetched from SQL Server via `Pricing.Api` REST endpoints.

- **UI-12 (No Blocking Browser Dialogs):** NEVER use window.alert(), window.confirm(), or window.prompt(); surface feedback via an inline accessible GOV.UK notification banner (govuk-notification-banner) with 
ole="alert" or ria-live="polite".
ï»¿# Standard: Angular & Public-Sector UI Practices (Angular Style Guide + GOV.UK / WCAG 2.2 AA)
- **ANG-01 (Modern Angular):** Use standalone components, `inject()`, reactive signals/computed state, and strict TypeScript typing (no `any`).
- **ANG-02 (Reactive Accuracy):** Client-side calculated totals MUST update synchronously on every input/change event and match backend domain calculations to the penny.
- **ANG-03 (Component Granularity):** Decompose distinct UI regions into focused standalone components with shared CSS tokens in `styles.scss` so visual/accessibility changes stay isolated.
- **UI-01 (GOV.UK Design System & Contrast):** Use high-contrast surfaces (`#0B0C0C` primary text/header, `#FFFFFF` cards, `#F3F2F1` canvas, `#1D70B8` primary accent, `#00703C` positive action, `#D4351C` destructive action) with minimum `4.5:1` text contrast (WCAG SC 1.4.3) and `font-variant-numeric: tabular-nums` on numeric/currency columns.
- **UI-02 (Dragging Movements â€” WCAG 2.2 SC 2.5.7):** Any pointer drag-and-drop interaction MUST provide an accessible single-pointer/keyboard button alternative (such as an explicit Add, Move, or Remove button).
- **UI-03 (Focus & Target Size â€” WCAG 2.2 SC 2.4.11, 2.4.13, 2.5.8):** Interactive controls MUST meet at least `24x24 CSS px` (`44x44px` preferred), display a visible `3px solid #FFDD00` focus outline, and never be obscured by sticky headers or panels (`scroll-padding-top`).
- **UI-04 (Forms & Dynamic Status â€” WCAG SC 1.3.1, 4.1.2, 4.1.3):** Every form control MUST have an explicit `<label>` or `aria-label`, icon-only buttons MUST have descriptive `aria-label` text, and dynamically updated summary or status regions MUST use `aria-live="polite"` without stealing focus.
- **UI-05 (Automated Accessibility & E2E Gate):** UI changes MUST pass `npm run build` and Playwright E2E tests including an `@axe-core/playwright` scan (`wcag2a`, `wcag2aa`, `wcag21a`, `wcag21aa`, `wcag22aa`) with zero violations.
- **UI-06 (Responsive Reflow â€” WCAG 2.2 SC 1.4.10):** Layouts MUST reflow cleanly down to `320px` CSS width with zero horizontal page scrolling (`document.documentElement.scrollWidth <= window.innerWidth`), stacking multi-column desktop layouts into a single column below `768px`.
- **UI-07 (Mobile Touch & Drag-and-Drop Ergonomics):** On touch/mobile viewports (`< 768px`), drag-and-drop gestures MUST NOT block vertical page scrolling; users MUST be able to assign/move items via single-tap buttons or selectors (`>= 44x44px` touch targets with `>= 8px` gap).
- **UI-08 (Multi-Viewport E2E & Screenshot Gate):** Visual Before/After review artifacts and Playwright E2E checks MUST cover both Desktop (`1280x800`) and Mobile (`375x812`) viewports.
- **UI-09 (GDS / GOV.UK Service Chrome):** Render an authentic UK public-sector service layout: full-width `#0B0C0C` header bar with `#1D70B8` bottom border, `BETA` phase banner (`#F3F2F1` with `#1D70B8` tag), primary navigation bar (`>= 44px` tap height, `aria-current="page"` on active route), and a `#F3F2F1` Open Government Licence-style footer.
- **UI-10 (Zero Hardcoded Lookup Data):** Angular components and services MUST NEVER hardcode rate cards, workstream lists, or seed estimates; all reference data must be fetched from SQL Server via `Pricing.Api` REST endpoints.

- **UI-11 (Supplier Copyright & Attribution):** When using govuk-frontend, replace stock Â© Crown copyright and Open Government Licence v3.0 footer boilerplate with accurate supplier/application attribution (never claim Crown Copyright on non-Crown software).
- **ANG-06 (Zoneless/Signal Reactivity & Standalone Playwright Mocking):** Use Angular `signal()` / `computed()` for reactive UI state (never plain mutable properties that require Zone.js), and ALWAYS mock `**/api/**` routes via `page.route()` in Playwright E2E tests because Playwright's `webServer` runs `ng serve` without the `.NET` backend.
 Never capture fter.png in an unmocked standalone screenshot spec without first asserting the expected UI state (e.g., green success banner, zero 502 Bad Gateway proxy errors).

- **UI-13 (Visible GDS Labels Required):** Every <input>, <select>, and <textarea> MUST have a visible, localized <label class="govuk-label" for="..."> (never rely solely on ria-label or placeholder, which pass xe-core while failing WCAG 3.3.2 / GDS).

- **ANG-07 (Feature-Scoped E2E & Modular Files — No Monolith Bloat):** NEVER append new feature tests into e2e/estimator.spec.ts; create a dedicated e2e/ab-XXXX-<feature>.spec.ts file per story, iterate against that single spec during development (
px playwright test e2e/ab-XXXX-...), and run full 
pm run test:e2e once at final sign-off.

- **UI-14 (Selective Walkthrough & Failure Videos):** Playwright retains video/traces on failure globally (etain-on-failure) and records walkthrough .webm videos (ideo: 'on') for new e2e/ab-XXXX-*.spec.ts feature scenarios (zero token cost). Keep 	est-results/ gitignored, and list the local .webm walkthrough path in Section 5 of specs/reviews/AB-XXXX-review-pack.md.
 Each 	est('Scenario: ...') in e2e/ab-XXXX-*.spec.ts produces its own short .webm video; list each scenario's clip individually in Section 5 as - **Scenario: <Title>**: [Watch Video](../../src/client/test-results/<folder>/video.webm).
 Copy passing feature walkthrough .webm clips into specs/reviews/videos/ab-XXXX-<scenario>.webm (tracked in Git so they pull cleanly to any workstation) and link to ideos/ab-XXXX-<scenario>.webm in Section 5 of AB-XXXX-review-pack.md, while keeping raw src/client/test-results/ gitignored.

- **UI-15 (GDS Action Feedback, Double-Click Protection & Configurable Timeouts)**:
  - Every mutating `<button class="govuk-button">` MUST include `data-prevent-double-click="true"`, disable (`[disabled]="isBusy()"`, `[attr.aria-disabled]="isBusy()"`) while an async request is in flight, and switch to a localized active progress label (e.g., `"Saving…"` / `"Exporting…"`).
  - Clear any prior notification banner when a new mutation starts and include a `HH:mm:ss` timestamp in success confirmations so repeated saves are visually unmistakable.
  - Enforce a default `10,000 ms` HTTP timeout in a shared `HttpInterceptor` backed by an `HttpContextToken<number>(() => 10_000)` so long-running endpoints (e.g., CSV/Markdown exports) can opt into longer timeouts (`60_000 ms`) while slow/stalled calls fail politely with a localized GOV.UK error banner and re-enable buttons.

- **UI-16 (True Before Screenshots):** Capture specs/reviews/assets/AB-XXXX-before.png BEFORE modifying any Angular template or component file so efore.png shows the actual baseline UI rather than the newly implemented feature.

- **ANG-08 (Numeric Output Assertions on Every UI Control):** Every Playwright E2E test that toggles a commercial model, checkbox, discount, or role allocation MUST explicitly assert that Gross Total (and Save Estimate) remains visible and that its rendered £ text changes to the exact expected arithmetic value.

- **ANG-10 (Valid, Warning & Invalid Button Outcome Coverage):** Every new UI action button in e2e/ab-XXXX-<feature>.spec.ts MUST be clicked against the real API and assert rendered UI output across **valid** (success state), **warning** (validation/audit findings), and **invalid** (error banner/400-403) outcomes, while exhaustive field/role permutations live in fast .NET WebApplicationFactory API specs.

- **UI-17 (Meaningful After Screenshots & Human-Readable Video Pacing):** Capture AB-XXXX-after.png directly on the changed UI state (e.g., showing the active localized banner or newly rendered panel, never an idle landing page), and add wait page.waitForTimeout(600) after key user actions in walkthrough tests so .webm frames are clearly readable during human review.
