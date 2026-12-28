# Defect: AB#1089 — Localize Notification Banner Title & Messages Across en-GB, cy-GB, and gd-GB
- **Priority**: P1 | **Sponsor**: Product Owner | **Status**: Ready (Defect)
- **Scope**: `src/client` (`i18n.ts`, `notification.component.ts`, `pricing-state.service.ts`, `e2e/ab-1089-banner-i18n.spec.ts`)

## Problem Description
When switching the active language to Cymraeg (`cy-GB`) or Gàidhlig (`gd-GB`), the GOV.UK notification banner heading (`success` / `error`) and save/update/delete status messages remain hardcoded in English (`"Estimate saved successfully!"`) instead of translating with the active locale.

## Acceptance Criteria
1. Add localized keys for notification banner titles (`Success` / `Llwyddiant` / `Soirbheachas`, `Error` / `Gwall` / `Mearachd`) and save/update/delete status messages in `src/client/src/app/i18n.ts`.
2. Update `NotificationComponent` and `PricingStateService` to resolve localized strings reactively when the active language signal changes (capitalizing `"Success"` / `"Error"` properly in `en-GB` as well).
3. **Zero-Token Static i18n Key Parity Check**: Add a lightweight automated check verifying that `en-GB`, `cy-GB`, and `gd-GB` define the exact same set of translation keys (and none are blank), plus a targeted Playwright assertion verifying that switching to `gd-GB` displays `"Soirbheachas"` and the Gàidhlig save message without re-running the entire E2E suite 3×.

4. **Visual Evidence Gate (UI-17)**: Trigger an active notification banner FIRST, and **while that banner remains open on screen**, switch the language selector to cy-GB (wait page.waitForTimeout(600)) and then gd-GB (wait page.waitForTimeout(600) + capture AB-1089-after.png showing Soirbheachas / Mearachd and the Gàidhlig message visibly rendered).

## First-Pass Verification Artifacts (AB-1089)
- **E2E Spec**: `src/client/e2e/ab-1089-walkthrough.spec.ts` (run via `npx playwright test e2e/ab-1089-walkthrough.spec.ts` only; include `data-testid="e2e-caption"` step overlays with 800ms holds).
- **Screenshots**: `specs/reviews/assets/AB-1089-before.png` and `specs/reviews/assets/AB-1089-after.png`.
- **Video**: `specs/reviews/videos/ab-1089.webm` (single self-contained walkthrough video for AB-1089 only).
- **Review Pack**: `specs/reviews/AB-1089-review-pack.md` containing `git diff --stat master`, 3-Outcome test proof, and working relative links to all 3 media artifacts.
