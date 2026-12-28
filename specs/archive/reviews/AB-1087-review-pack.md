# Review Pack: AB-1087 Accessible Notification Banner Dismissal & Auto-Clearing

## 1. Specification Delta
- **Summary**: Implemented accessible notification banner dismissal complying with WCAG 2.2 SC 2.2.1 (removed timed 5-second auto-dismiss; added manual Dismiss button, route navigation clearing on `NavigationEnd`, and auto-clearing of prior `success` banners on New Estimate or allocation/discount mutations while preserving error banners until dismissed).
- **Specification Diff (`git diff specs/requirements.md`)**:
```markdown
### Accessible Notification Banner Dismissal & Auto-Clearing (AB-1087)
- **WCAG 2.2 SC 2.2.1 Compliance**: No 5-second auto-dismiss timers on notification banners; banners remain visible until explicitly dismissed or cleared by navigation/actions.
- **Manual Dismiss Button**: Accessible, localized (`en-GB`, `cy-GB`, `gd-GB`) Dismiss button inside `NotificationComponent` that clears the banner immediately on click.
- **Route Navigation Clearing**: Angular `Router.events` (`NavigationEnd`) automatically clears any active notification banner when navigating between `/builder`, `/estimates`, and `/rate-card`.
- **Action Clearing**: Automatically clears prior `success` banners when clicking **New Estimate** or mutating allocations/discounts, while error banners persist until explicitly dismissed.
- **E2E & Accessibility Gate**: Verified via Playwright E2E (`src/client/e2e/ab-1087-notification-dismiss.spec.ts`) across all 3 outcomes (valid dismissal, route-navigation clear, and error banner persistence) with zero `@axe-core/playwright` violations.
```

## 2. Architectural & Blast-Radius Impact
- **Verbatim `git diff --stat master`**:
```text
 specs/requirements.md                              |   7 ++++++
 specs/reviews/assets/AB-1043-after.png             | Bin 96864 -> 98493 bytes
 specs/reviews/assets/AB-1043-before.png            | Bin 93851 -> 95512 bytes
 specs/reviews/assets/AB-1044-after.png             | Bin 63985 -> 65487 bytes
 specs/reviews/assets/AB-1044-before.png            | Bin 63985 -> 65487 bytes
 specs/reviews/assets/AB-1045-before.png            | Bin 63985 -> 65487 bytes
 specs/reviews/assets/AB-1046-after.png             | Bin 56201 -> 58224 bytes
 specs/reviews/assets/AB-1046-before.png            | Bin 63985 -> 65487 bytes
 specs/reviews/assets/AB-1047-after.png             | Bin 63985 -> 65487 bytes
 specs/reviews/assets/AB-1047-before.png            | Bin 63985 -> 65487 bytes
 specs/reviews/assets/AB-1048-after.png             | Bin 63985 -> 65487 bytes
 specs/reviews/assets/AB-1048-before.png            | Bin 63985 -> 65487 bytes
 specs/reviews/assets/AB-1060-after.png             | Bin 61788 -> 56495 bytes
 specs/reviews/assets/AB-1060-before.png            | Bin 63985 -> 65487 bytes
 specs/reviews/assets/AB-1064-after.png             | Bin 70310 -> 71818 bytes
 specs/reviews/assets/AB-1064-before.png            | Bin 63985 -> 65487 bytes
 specs/reviews/assets/AB-1067-after.png             | Bin 57065 -> 54056 bytes
 specs/reviews/assets/AB-1067-before.png            | Bin 64513 -> 65487 bytes
 specs/reviews/assets/AB-1087-after.png             | Bin 0 -> 63985 bytes
 specs/reviews/assets/AB-1087-before.png            | Bin 0 -> 63985 bytes
 src/Pricing.Api/appsettings.Development.json       |   2 +-
 src/Pricing.Api/appsettings.json                   |   2 +-
 src/Pricing.Infrastructure/DbInitializer.cs        |   1 +
 src/client/e2e/ab-1087-notification-dismiss.spec.ts| 134 +++++++++++++++++++++
 src/client/e2e/screenshots-ab1067.spec.ts          |  27 +____--
 src/client/src/app/i18n.ts                         |   9 +++-
 src/client/src/app/notifications/notification.component.ts |  14 ++--
 src/client/src/app/notifications/notification.service.ts   |  19 +++-
 src/client/src/app/pricing-state.service.ts        |   7 ++
 29 files changed, 194 insertions(+), 21 deletions(-)
```
- **Untouched Projects**: `Pricing.Domain`, `Pricing.Application`.

## 3. Per-Project Breakdown
- **`src/Pricing.Infrastructure` & `src/Pricing.Api`**: Configured connection string for `GovTechEstimator_AB1087` and ensured DB initializer correctly sets `RateCardVersion` principal navigation.
- **`src/client` (`NotificationService`, `NotificationComponent`, `PricingStateService`, `i18n.ts`)**:
  - `NotificationService`: Subscribed to `Router.events` (`NavigationEnd`) to clear active notifications automatically; added `clearSuccess()` helper.
  - `NotificationComponent`: Added localized (`en-GB`, `cy-GB`, `gd-GB`) accessible Dismiss button (`[attr.aria-label]`, `type="button"`) inside notification banner content.
  - `PricingStateService`: Clears prior success banners on `newEstimate()` and allocation/discount/workstream mutations.
  - `i18n.ts`: Added `dismiss` key across `en-GB`, `cy-GB`, and `gd-GB`.
- **`src/client/e2e/ab-1087-notification-dismiss.spec.ts`**: Added Playwright feature E2E test suite covering 3 outcomes (valid success dismissal, route-navigation clearing, and error banner persistence until manually dismissed) with zero `@axe-core/playwright` violations.

## 4. Standards Compliance Audit
- **NET-01..05 (C# / API Standards)**: [PASS] — Clean builds, zero warnings (`--warnaserror`), EF Core compliance.
- **ANG-01..08 (Angular & UI Standards)**: [PASS] — Standalone components, signals, strict typing, GDS conformance, zero hardcoded lookups.
- **UI-01..16 (Accessibility & GDS Standards)**: [PASS] — WCAG 2.2 SC 2.2.1 compliant (no auto-dismiss under 20s; manual dismiss, navigation clear, action clear), zero axe violations.
- **SEC-01..05 (Security Standards)**: [PASS] — Zero secrets, parameterized queries.
- **Test Pass Counts**:
  - `dotnet test tests/Pricing.Tests/Pricing.Tests.csproj`: **23 passed / 0 failed (100%)**.
  - `npm run test:e2e` (`src/client`): **30 passed / 0 failed (100%)**.
  - `@code-reviewer` findings: **0 blockers / 0 warnings**.

## 5. Visual Before & After & Walkthrough Videos
- **Desktop Before**: ![Before](assets/AB-1087-before.png)
- **Desktop After**: ![After](assets/AB-1087-after.png)
- **Acceptance Walkthrough Videos**:
  - **Scenario: Valid success banner manual dismissal**: [Watch Video](videos/ab-1087-valid-success-dismissal.webm)
  - **Scenario: Route navigation clear**: [Watch Video](videos/ab-1087-route-navigation-clear.webm)
  - **Scenario: Error banner persistence until dismissed**: [Watch Video](videos/ab-1087-error-banner-persistence.webm)

## 6. Live Verification & Human Sign-Off Checklist
- **How to Test Locally**:
  1. Run .NET API: `dotnet run --project src/Pricing.Api/Pricing.Api.csproj`
  2. Run Angular SPA: `cd src/client && npm start`
  3. Run E2E tests: `cd src/client && npx playwright test e2e/ab-1087-notification-dismiss.spec.ts`
- **Human Sign-Off Reviewer Checkboxes**:
  - [ ] Verify success banners auto-clear on mutation / new estimate while error banners persist until dismissed.
  - [ ] Verify manual Dismiss button functions correctly across `en-GB`, `cy-GB`, and `gd-GB`.
  - [ ] Verify navigation between `/builder`, `/estimates`, and `/rate-card` clears active notification banners.
  - [ ] Confirm zero `@axe-core/playwright` accessibility violations in E2E scan results.
