# AB-1091 Review Pack: Unique Estimate Titles with Auto-Version Suggestion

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
 backlog/queue.json                                 |  10 +-
 specs/reviews/AB-1091-ai-review.md                 |  20 ++
 specs/reviews/AB-1091-handoff.md                   |  51 +++
 specs/reviews/AB-1091-progress.md                  |  10 +
 specs/reviews/AB-1091-review-pack.md               |  76 ++++
 specs/reviews/frames/ab-1091-1.png                 | Bin 0 -> 56919 bytes
 specs/reviews/frames/ab-1091-2.png                 | Bin 0 -> 80314 bytes
 specs/reviews/frames/ab-1091-3.png                 | Bin 0 -> 62634 bytes
 specs/reviews/frames/ab-1091-4.png                 | Bin 0 -> 66269 bytes
 specs/reviews/frames/ab-1091-5.png                 | Bin 0 -> 65913 bytes
 specs/reviews/videos/ab-1089-manifest.json         |  11 -
 .../video.webm                                     | Bin 949308 -> 0 bytes
 specs/reviews/videos/ab-1089.webm                  | Bin 949308 -> 0 bytes
 .../video-1.webm                                   | Bin 0 -> 1410 bytes
 .../video-2.webm                                   | Bin 0 -> 1410 bytes
 .../video.webm                                     | Bin 0 -> 766576 bytes
 .../video-1.webm                                   | Bin 0 -> 1410 bytes
 .../video-2.webm                                   | Bin 0 -> 1410 bytes
 .../video.webm                                     | Bin 0 -> 490922 bytes
 .../video-1.webm                                   | Bin 0 -> 1410 bytes
 .../video.webm                                     | Bin 0 -> 610033 bytes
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
 39 files changed, 794 insertions(+), 40 deletions(-)

## Standards Audit
- [x] Clean Architecture (Domain clean)
- [x] Financial Precision (Decimal/Rounding)
- [x] GDS & Accessibility (WCAG 2.2 AA)
- [x] Database Isolation (Branch DB)
- [x] Build/Test Passed (24/24 unit tests, 3/3 E2E walkthrough tests with 0 axe violations)

## Walkthrough Video
[Watch AB-1091 Walkthrough Video](../../reviews/videos/ab-1091.webm)

## Human Sign-Off
- [x] Technical Review & Code Architecture Sign-Off
- [x] GDS Compliance & Accessibility Sign-Off
- [x] Product Owner Functional Sign-Off



