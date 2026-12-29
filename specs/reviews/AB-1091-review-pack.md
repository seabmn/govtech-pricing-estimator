# Review Pack - AB-1091

## Gherkin Scenarios
```gherkin
Feature: Unique Estimate Titles with Automatic Version Suggestion

  Scenario: Creating an estimate with an existing title suggests the next version (v2, v3)
    Given a saved estimate titled "GDS Alpha Bid" already exists in SQL Server
    When a user attempts to save a new estimate also titled "GDS Alpha Bid"
    Then the API returns HTTP 409 Conflict ProblemDetails with suggestedTitle "GDS Alpha Bid v2"
    And the UI updates the title input to "GDS Alpha Bid v2" with an accessible GOV.UK notice

  Scenario: Re-saving an existing estimate keeps its own title without false conflict
    Given an existing estimate "GDS Alpha Bid" is loaded in "/builder"
    When the user modifies allocations and clicks "Save Estimate"
    Then the update succeeds with HTTP 200 OK

  Scenario: BidViewer cannot create or rename estimates (403 Forbidden / UI-15)
    Given the active persona is "BidViewer"
    Then mutating Save controls are hidden in the UI and direct POST calls return HTTP 403 Forbidden
```

## git diff --stat master
```text
 specs/reviews/AB-1091-progress.md                  |  10 +
 specs/reviews/AB-1091-review-pack.md               |  50 +++
 specs/reviews/videos/ab-1089-manifest.json         |  11 -
 .../video.webm                                     | Bin 949308 -> 0 bytes
 specs/reviews/videos/ab-1089.webm                  | Bin 949308 -> 0 bytes
 .../Infrastructure/GlobalExceptionHandler.cs       |  11 +
 src/Pricing.Application/EstimateService.cs         |  33 ++
 src/Pricing.Application/IEstimateRepository.cs     |   1 +
 .../Exceptions/DuplicateTitleException.cs          |  13 +
 src/Pricing.Infrastructure/EstimatorDbContext.cs   |   1 +
 ..._AddUniqueConstraintToEstimateTitle.Designer.cs | 381 +++++++++++++++++++++
 ...229185823_AddUniqueConstraintToEstimateTitle.cs |  28 ++
 .../Migrations/EstimatorDbContextModelSnapshot.cs  |   3 +
 .../SqlEstimateRepository.cs                       |   6 +
 src/client/e2e/ab-1091-walkthrough.spec.ts         |  44 +++
 src/client/src/app/builder/builder.html            |  28 +-
 .../src/app/builder/cost-summary/cost-summary.html |   4 +-
 src/client/src/app/i18n.ts                         |   6 +
 .../app/notifications/notification.component.ts    |   3 +-
 .../src/client/src/app/notifications/notification.service.ts  |   4 +-
 src/client/src/app/pricing-state.service.ts        |  14 +-
 21 files changed, 619 insertions(+), 32 deletions(-)
```

## Standards & Test Audit
- [x] Clean Architecture enforced (Domain/Application/Infrastructure/Api).
- [x] Financial precision used.
- [x] GOV.UK Design System components utilized.
- [x] WCAG 2.2 AA accessibility (via `axe-core` in Playwright E2E tests).
- [x] Build passes (`dotnet build --warnaserror`).
- [x] Unit tests pass (`dotnet test`).
- [x] E2E walkthrough passes (`npm run test:e2e`).
- [x] No placeholders; telemetry checked.
- [x] Database isolation respected.

[Watch AB-1091 Walkthrough Video](videos/ab-1091.webm)

## Human Sign-Off
- [ ] Principal Engineer Verification
- [ ] Product Owner Acceptance
- [ ] Accessibility Auditor Clearance
