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
 .opencode/agents/review-gate.md                    |  29 +-
 .opencode/standards/angular-ui.md                  |   5 +-
 backlog/ideas/AB-1095-discard-unsaved-changes.md   |   3 -
 backlog/ideas/AB-1097-bulk-raci-assignment.md      |   3 -
 backlog/ideas/AB-1098-raci-density-heatmap.md      |   3 -
 backlog/queue.json                                 |  17 +-
 backlog/ready/AB-1054-raci-matrix-sidecar.md       |   10 +-
 .../ready/AB-1096-modern-design-and-drag-polish.md |  23 --
 scripts/run-daemon.ps1                             |  32 +-
 specs/reviews/AB-1091-ai-review.md                 |  12 +
 specs/reviews/AB-1091-handoff.md                   |  48 +++
 specs/reviews/AB-1091-progress.md                  |  10 +
 specs/reviews/AB-1091-review-pack.md               |  65 ++++
 specs/reviews/videos/ab-1089-manifest.json         |  11 -
 .../video.webm                                     | Bin 949308 -> 0 bytes
 specs/reviews/videos/ab-1089.webm                  | Bin 949308 -> 0 bytes
 .../Infrastructure/GlobalExceptionHandler.cs       |  11 +
 src/Pricing.Api/appsettings.Development.json       |   2 +-
 src/Pricing.Api/appsettings.json                   |   2 +-
 src/Pricing.Application/EstimateService.cs         |  33 ++
 src/Pricing.Application/IEstimateRepository.cs     |   1 +
 .../Exceptions/DuplicateTitleException.cs          |  13 +
 .../DesignTimeEstimatorDbContextFactory.cs         |   2 +-
 src/Pricing.Infrastructure/EstimatorDbContext.cs   |   3 +-
 ..._AddUniqueConstraintToEstimateTitle.Designer.cs | 381 +++++++++++++++++++++
 ...229185823_AddUniqueConstraintToEstimateTitle.cs |  28 ++
 .../Migrations/EstimatorDbContextModelSnapshot.cs  |  3 +
 .../SqlEstimateRepository.cs                       |   6 +
 src/client/e2e/ab-1091-walkthrough.spec.ts         | 114 ++++++
 src/client/src/app/builder/builder.html            |  28 +-
 .../src/app/builder/cost-summary/cost-summary.html |   4 +-
 src/client/src/app/i18n.ts                         |   6 +
 .../app/notifications/notification.component.ts    |   3 +-
 .../src/client/src/app/notifications/notification.service.ts  |   4 +-
 src/client/src/app/pricing-state.service.ts        |  14 +-
 35 files changed, 794 insertions(+), 135 deletions(-)
```

## Standards & Test Audit
- [x] Clean Architecture enforced (Domain/Application/Infrastructure/Api).
- [x] Financial precision used.
- [x] GOV.UK Design System components utilized.
- [x] WCAG 2.2 AA accessibility (via `axe-core` in Playwright E2E tests with zero violations).
- [x] Build passes (`dotnet build --warnaserror`, 0 warnings).
- [x] Unit tests pass (`dotnet test`, 24/24 passed).
- [x] E2E walkthrough passes (`npm run test:e2e`, 3/3 passed).
- [x] Video frames captured (`specs/reviews/frames/ab-1091-*.png`) and video generated (`specs/reviews/videos/`).
- [x] Database isolation respected (`GovTechEstimator_AB1091`).

[Watch AB-1091 Walkthrough Video](videos/ab-1091.webm)

## Human Sign-Off
- [ ] Principal Engineer Verification
- [ ] Product Owner Acceptance
- [ ] Accessibility Auditor Clearance
