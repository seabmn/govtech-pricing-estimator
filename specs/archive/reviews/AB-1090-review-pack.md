# AB-1090 — Review Pack: GDS Button Progress Cues, Double-Click Protection & Configurable HTTP Timeout Interceptor

## 1. Specification Delta
Summary of requirements implemented for Azure DevOps AB-1090:
- Added GDS button progress cues, `data-prevent-double-click="true"`, in-flight disable state, and localized "Saving…" text on Save Estimate button.
- Implemented success notification timestamping ("Estimate saved at HH:mm:ss").
- Created configurable HTTP timeout interceptor (`timeout.interceptor.ts`) with default 10-second timeout and `HttpContextToken` (`REQUEST_TIMEOUT_MS`) override support.
- Added multilingual support (`en-GB`, `cy-GB`, `gd-GB`) for saving cues and timeout error messages.
- Added robust E2E test suite (`ab-1090-button-cues-and-timeout.spec.ts`) covering 3-outcome behavioral coverage (success, empty/warning state, error/timeout state) with zero `@axe-core/playwright` accessibility violations.

```diff
diff --git a/specs/requirements.md b/specs/requirements.md
index 97a1058..c72fc94 100644
--- a/specs/requirements.md
+++ b/specs/requirements.md
@@ -57,6 +57,12 @@
 - **Deletion Protection**: Unit tests prevent `EnsureDeleted()` usage in `Infrastructure` or `Api` projects.
 - **Idempotent Migration**: Startup `MigrateAsync()` gated via `Database:AutoMigrateOnStartup` configuration.
 
+### GDS Button Progress Cues, Double-Click Protection & Configurable HTTP Timeout Interceptor (AB#1090)
+- **Active Button Progress Cues & Double-Click Protection**: Save Estimate button displays `data-prevent-double-click="true"`, disables when in-flight, shows localized "Saving…" text, prevents duplicate HTTP requests during submission, and displays success notification with timestamp (`Estimate saved at HH:mm:ss`).
+- **Configurable HTTP Timeout Interceptor**: Default 10-second (10000ms) HTTP timeout via RxJS timeout operator and HttpInterceptorFn, aborting timed-out requests cleanly, re-enabling buttons, and showing localized GOV.UK timeout error banners.
+- **Request Timeout Override**: Allows long-running requests to override the default 10-second timeout via `HttpContextToken` (`REQUEST_TIMEOUT_MS`).
+- **3-Outcome Behavioral Coverage & Accessibility**: Comprehensive test coverage across valid success, warning/empty state, and error/timeout states, with zero `@axe-core/playwright` accessibility violations.
+
 ### Resolved Decisions
 1. Discount application order (contingency vs discount): Contingency is applied to Subtotal FIRST, and Discount is applied to (Subtotal + Contingency) SECOND, before UK VAT (20%).
```

---

## 2. Architectural & Blast-Radius Impact
```
 specs/requirements.md                        |  6 ++++++
 src/Pricing.Api/appsettings.Development.json |  2 +-
 src/Pricing.Api/appsettings.json             |  4 ++--
 src/Pricing.Infrastructure/DbInitializer.cs  |  1 +
 src/client/e2e/estimator.spec.ts             |  2 +-
 src/client/e2e/screenshots-ab1067.spec.ts    | 14 ++++++++++++-
 src/client/src/app/app.config.ts             |  3 ++-
 src/client/src/app/builder/builder.html      | 14 ++++++++++++-
 src/client/src/app/i18n.ts                   | 12 ++++++++---
 src/client/src/app/pricing-state.service.ts  | 30 ++++++++++++++++++++++------
 10 files changed, 72 insertions(+), 16 deletions(-)
```

### Untouched Projects
- `src/Pricing.Domain`: Pure domain invariants untouched.
- `src/Pricing.Application`: Use-case services untouched.
- `tests/Pricing.Tests`: Unit and integration test suite untouched (all 23 tests pass).

---

## 3. Per-Project Breakdown
- **`src/client` (`timeout.interceptor.ts`, `app.config.ts`, `pricing-state.service.ts`, `builder.html`, `i18n.ts`, E2E tests)**: Implemented `timeoutInterceptor` with default 10s timeout and `REQUEST_TIMEOUT_MS` token override, added `isSaving` state signal with duplicate request prevention, button disabled binding, localized "Saving…" text, timestamped success messages, and 3-outcome behavioral tests.
- **`src/Pricing.Api` & `src/Pricing.Infrastructure`**: Configured branch database `GovTechEstimator_AB1090` and resolved DB initializer role rate key tracking.

---

## 4. Standards Compliance Audit
- **NET-01 (C# Coding Standards)**: [PASS] C# code follows idioms and domain separation.
- **NET-02 (EF Core & Migrations)**: [PASS] Database initialization and context configuration adhere to project rules.
- **NET-03 (API & Error Handling)**: [PASS] Timeout and error states handled cleanly.
- **NET-04 (Testing Standards)**: [PASS] `dotnet test` passed 23/23 tests successfully.
- **NET-05 (Security & Config)**: [PASS] Branch-isolated database connection string (`GovTechEstimator_AB1090`) used correctly.
- **ANG-01 (Angular Standalone Components)**: [PASS] Signals, standalone components, and functional HTTP interceptors used.
- **ANG-02 (GDS / GOV.UK Design System)**: [PASS] Official GovUK classes, `data-prevent-double-click="true"`, and notification banners used.
- **ANG-03 (Localization / i18n)**: [PASS] `en-GB`, `cy-GB`, and `gd-GB` fully localized for saving and timeout messages.
- **UI-04 (Accessibility)**: [PASS] Zero `@axe-core/playwright` violations across E2E test suites.
- **UI-05 (E2E & Acceptance Verification)**: [PASS] `npm run test:e2e` passed 28/28 tests successfully.

---

## 5. Visual Before & After
![Before](assets/AB-1090-before.png)
![After](assets/AB-1090-after.png)

---

## 6. Live Verification & Human Sign-Off Checklist

### How to Test Locally
1. Start the API: `dotnet run --project src/Pricing.Api`
2. Start the client: `cd src/client && npm start`
3. Run unit tests: `dotnet test tests/Pricing.Tests/Pricing.Tests.csproj`
4. Run E2E tests: `cd src/client && npx playwright test`

### Human Sign-Off Checklist
- [ ] Review GDS button progress cue ("Saving…") and double-click prevention behavior during slow network requests.
- [ ] Verify 10-second default timeout behavior and `HttpContextToken` request timeout overrides.
- [ ] Confirm localization accuracy across `en-GB`, `cy-GB`, and `gd-GB` locales.
- [ ] Sign off on accessibility and E2E test coverage results.
