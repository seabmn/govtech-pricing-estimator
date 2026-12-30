# AB-1091 Review Pack: Unique Estimate Titles

## Behavioral Gherkin Scenarios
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

## git diff --stat master
 .opencode/agents/review-gate.md                    |  29 +-
 .opencode/standards/angular-ui.md                  |   5 +-
 backlog/ideas/AB-1095-discard-unsaved-changes.md   |   3 -
 backlog/ideas/AB-1097-bulk-raci-assignment.md      |   3 -
 backlog/ideas/AB-1098-raci-density-heatmap.md      |   3 -
 backlog/queue.json                                 |  17 +-
 backlog/ready/AB-1054-raci-matrix-sidecar.md       |  10 +-
 .../ready/AB-1096-modern-design-and-drag-polish.md |  23 --
 scripts/run-daemon.ps1                             |  32 +-
 specs/reviews/AB-1091-ai-review.md                 |  20 ++
 specs/reviews/AB-1091-handoff.md                   |  53 +++
 specs/reviews/AB-1091-progress.md                  |  10 +
 specs/reviews/AB-1091-review-pack.md               |  79 +++++
 specs/reviews/frames/ab-1091-1.png                 | Bin 0 -> 56601 bytes
 specs/reviews/frames/ab-1091-2.png                 | Bin 0 -> 57491 bytes
 specs/reviews/frames/ab-1091-3.png                 | Bin 0 -> 57662 bytes
 specs/reviews/frames/ab-1091-4.png                 | Bin 0 -> 66269 bytes
 specs/reviews/frames/ab-1091-5.png                 | Bin 0 -> 65913 bytes
 specs/reviews/videos/ab-1089-manifest.json         |  11 -
 .../video.webm                                     | Bin 949308 -> 0 bytes
 specs/reviews/videos/ab-1089.webm                  | Bin 949308 -> 0 bytes
 .../video-1.webm                                   | Bin 0 -> 1410 bytes
 .../video-2.webm                                   | Bin 0 -> 1410 bytes
 .../video.webm                                     | Bin 0 -> 720741 bytes
 .../video-1.webm                                   | Bin 0 -> 1410 bytes
 .../video-2.webm                                   | Bin 0 -> 1410 bytes
 .../video.webm                                     | Bin 0 -> 515441 bytes
 .../video-1.webm                                   | Bin 0 -> 1410 bytes
 .../video.webm                                     | Bin 0 -> 595526 bytes
 .../Infrastructure/GlobalExceptionHandler.cs       |  11 +
 src/Pricing.Application/EstimateService.cs         |  33 ++
 src/Pricing.Application/IEstimateRepository.cs     |   1 +
 .../Exceptions/DuplicateTitleException.cs          |  13 +
 .../DesignTimeEstimatorDbContextFactory.cs         |   2 +-
 src/Pricing.Infrastructure/EstimatorDbContext.cs   |   3 +-
 ..._AddUniqueConstraintToEstimateTitle.Designer.cs | 381 +++++++++++++++++++++
 ...229185823_AddUniqueConstraintToEstimateTitle.cs |  28 ++
 .../Migrations/EstimatorDbContextModelSnapshot.cs  |   3 +
 .../SqlEstimateRepository.cs                       |   6 +
 src/client/e2e/ab-1091-walkthrough.spec.ts         | 114 ++++++
 src/client/src/app/builder/builder.html            |  28 +-
 .../src/app/builder/cost-summary/cost-summary.html |   4 +-
 src/client/src/app/i18n.ts                         |   6 +
 .../app/notifications/notification.component.ts    |   3 +-
 .../src/client/src/app/notifications/notification.service.ts  |   4 +-
 src/client/src/app/pricing-state.service.ts        |  14 +-
 tests/Pricing.Tests/EstimateServiceTests.cs        |   2 +-
 47 files changed, 820 insertions(+), 134 deletions(-)

## Standards Audit
- [x] Clean Architecture (Domain clean)
- [x] Financial Precision (Decimal/Rounding)
- [x] GDS & Accessibility (WCAG 2.2 AA)
- [x] Database Isolation (Branch DB)
- [x] Build/Test Passed

## Walkthrough Video
[Watch AB-1091 Walkthrough Video](videos/ab-1091.webm)

## Human Sign-Off
- [ ] Human Sign-Off
