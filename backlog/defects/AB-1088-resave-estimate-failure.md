# Defect: AB#1088 — Fix 409 Conflict When Updating Draft Estimates Linked to Published Rate Card v1.0
- **Priority**: P1 | **Sponsor**: Product Owner | **Status**: Ready (Defect)
- **Scope**: `src/Pricing.Application` (`EstimateService.cs`), `tests/Pricing.Tests` (`EstimateServiceTests.cs`), `src/client/e2e/ab-1088-resave-estimate.spec.ts`

## Root Cause (Verified via Live DevTools Trace)
`AB#1051` seeded `RateCardVersion` `"v1.0"` with `IsLocked = true` (meaning the *rate card's day rates* are immutable) and mistakenly added a check in `EstimateService.UpdateEstimateAsync`, `UpdateAllocationsAsync`, and `DeleteEstimateAsync` that throws a `409 Conflict` `DomainException` whenever `rateCardVersion.IsLocked` is `true`. Consequently, any newly created Draft estimate linked to `"v1.0"` fails with `HTTP 409 Conflict` on its second save (`PUT /api/estimates/{id}`).

## Acceptance Criteria
1. Remove the `rateCardVersion.IsLocked` block from `EstimateService.UpdateEstimateAsync`, `UpdateAllocationsAsync`, and `DeleteEstimateAsync`—a published rate card's *day rates* are immutable (`POST /api/rate-card-versions`), whereas Draft estimates referencing that rate card version remain freely editable and deletable until the estimate itself is locked (`AB#1073`).
2. **Regression Test Gate (`.NET` Real-Seed Integration Test)**: Add a test in `tests/Pricing.Tests/EstimateServiceTests.cs` using the actual `DbInitializer`-seeded `"v1.0"` (`IsLocked = true`) rate card that creates a Draft estimate, adds a second allocation, calls `UpdateAllocationsAsync` and `UpdateEstimateAsync`, and asserts both succeed without `DomainException` while preserving `"v1.0"` day rates.
3. **Regression Test Gate (`Playwright E2E`)**: Add `src/client/e2e/ab-1088-resave-estimate.spec.ts` verifying: Save new estimate -> add additional resource -> click Save Estimate again -> green success banner appears (`200 OK`) with zero `409 Conflict` errors, and record the per-scenario `.webm` walkthrough clip in `specs/reviews/videos/`.
4. **Delete Estimate Round-Trip Gate (`.NET` + `Playwright E2E`)**:
   - Verify in `EstimateServiceTests.cs` that `DeleteEstimateAsync` succeeds (`true`) for a Draft estimate linked to the seeded `"v1.0"` (`IsLocked = true`) rate card.
   - Extend `src/client/e2e/ab-1088-resave-estimate.spec.ts` so it tests the complete lifecycle: **Create & Save estimate -> add resource & Re-Save (`200 OK`) -> navigate to `/estimates` -> click Delete (`200 OK`) -> verify row is removed and zero `409 Conflict` errors occur**.

5. **Dedicated Captioned E2E Video (UI-18)**: Add src/client/e2e/ab-1088-resave-and-delete.spec.ts with burned-in step captions (data-testid="e2e-caption", 800ms holds) demonstrating: (1) Save new Draft estimate (1.0), (2) Add second role and click Save Estimate again (200 OK, no 409 Conflict), (3) Navigate to /estimates and Delete (204 No Content), and (4) BidViewer 403 RBAC check. Link ONLY b-1088-*.webm in AB-1088-review-pack.md.

## First-Pass Verification Artifacts (AB-1088)
- **E2E Spec**: `src/client/e2e/ab-1088-walkthrough.spec.ts` (run via `npx playwright test e2e/ab-1088-walkthrough.spec.ts` only; include `data-testid="e2e-caption"` step overlays with 800ms holds).
- **Screenshots**: `specs/reviews/assets/AB-1088-before.png` and `specs/reviews/assets/AB-1088-after.png`.
- **Video**: `specs/reviews/videos/ab-1088.webm` (single self-contained walkthrough video for AB-1088 only).
- **Review Pack**: `specs/reviews/AB-1088-review-pack.md` containing `git diff --stat master`, 3-Outcome test proof, and working relative links to all 3 media artifacts.
