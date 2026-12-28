# Defect: AB#1087 — Accessible Notification Banner Dismissal (Manual Dismiss + Route & Action Clearing)
- **Priority**: P1 | **Sponsor**: Product Owner | **Status**: Ready (Defect)
- **Scope**: `src/client` (`NotificationService`, `NotificationComponent`, `App`, `PricingStateService`, `e2e/ab-1087-notification-dismiss.spec.ts`)

## Accessibility & GDS Standard (WCAG 2.2 SC 2.2.1)
- Do **NOT** use a 5-second auto-dismiss timer, as timed disappearance under 20 seconds violates WCAG 2.2 SC 2.2.1 (Timing Adjustable) and GDS notification banner guidance for assistive-technology users.
- Instead, clear banners deterministically on **manual Dismiss click**, **Angular route navigation (`NavigationEnd`)**, and **starting a new estimate / modifying allocations** after a prior save.

## Acceptance Criteria
1. Render an accessible, localized (`en-GB`, `cy-GB`, `gd-GB`) **Dismiss** button inside `NotificationComponent` that clears the banner immediately on click.
2. Subscribe to Angular `Router.events` (`filter(e => e instanceof NavigationEnd)`) to clear any active banner when navigating between `/builder`, `/estimates`, and `/rate-card`.
3. Clear any prior `success` banner automatically when the user clicks **New Estimate** or mutates allocations/discounts so stale save confirmations never persist over unsaved edits.
4. Verify via Playwright E2E (`src/client/e2e/ab-1087-notification-dismiss.spec.ts`) across all 3 outcomes (valid dismissal, route-navigation clear, and error banner persistence until dismissed) with zero `@axe-core/playwright` violations, and copy the passing `.webm` clip to `specs/reviews/videos/`.

