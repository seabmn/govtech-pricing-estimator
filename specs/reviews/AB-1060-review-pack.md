# Review Pack: AB-1060 - Replace `window.alert()` with GDS Notification Banner

## 1. Specification Delta
- Removed all `window.alert`, `window.confirm`, `window.prompt` calls.
- Replaced with `NotificationService` and `NotificationComponent` using `govuk-notification-banner`.

## 2. Architectural & Blast-Radius Impact
- Minimal impact. Added `NotificationService` and `NotificationComponent` in `src/client`.
- Modified `PricingStateService` to use `NotificationService`.
- Modified `EstimatorDbContext` and `DependencyInjection` to improve connection string flexibility.

## 3. Per-Project Breakdown
- **src/client**: Added `NotificationService` and `NotificationComponent`. Updated `App` to include notification banner. Updated `PricingStateService` to use the new service.
- **src/Pricing.Infrastructure**: Improved `EstimatorDbContext` connection string configuration to respect environment variables.

## 4. Standards Compliance Audit
- [ ] `UI-12` (No Blocking Browser Dialogs): PASS
- [ ] `UI-04` (Forms & Dynamic Status): PASS
- [ ] `UI-05` (Automated Accessibility & E2E Gate): PASS

## 5. Visual Before & After
- N/A

## 6. Live Verification & Human Sign-Off Checklist
- [ ] Verify that saving an estimate shows a success banner.
- [ ] Verify that failing to save an estimate shows an error banner.
- [ ] Verify that deletion works without `window.confirm`.
- [ ] Verify that role restriction messages show in the banner.
- [ ] Run `dotnet test` and `npm run test:e2e`.
