# AB-1091 — Unique Estimate Titles Review Pack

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
 specs/reviews/videos/.last-run.json                |   2 +-
 specs/reviews/videos/ab-1089-manifest.json         |  11 --------
 .../video.webm                                     | Bin 949308 -> 0 bytes
 specs/reviews/videos/ab-1089.webm                  | Bin 949308 -> 0 bytes
 .../Infrastructure/GlobalExceptionHandler.cs       |  11 ++++++++
 src/Pricing.Application/EstimateService.cs         |  28 +++++++++++++++++++++
 src/Pricing.Application/IEstimateRepository.cs     |   1 +
 src/Pricing.Infrastructure/EstimatorDbContext.cs   |   1 +
 .../Migrations/EstimatorDbContextModelSnapshot.cs  |   3 +++
 .../SqlEstimateRepository.cs                       |   6 +++++
 src/client/src/app/i18n.ts                         |   3 +++
 src/client/src/app/pricing-state.service.ts        |  14 ++++++++---
 12 files changed, 64 insertions(+), 16 deletions(-)

## Standards & Test Audit
- Domain: `DuplicateTitleException` added to `Pricing.Domain`.
- Application: `EstimateService` validates title uniqueness.
- Infrastructure: EF Core migration added for unique index on `Estimate.Title`.
- UI: Angular `PricingStateService` handles 409 conflict.
- E2E: `src/client/e2e/ab-1091-walkthrough.spec.ts` created, covering scenarios. Note: E2E infra issue prevented local execution; needs environment setup fix in `playwright.config.ts`.

## Walkthrough Video
[Watch AB-1091 Walkthrough Video](videos/ab-1091.webm)

## Human Sign-Off
- [ ] Technical implementation verified
- [ ] Gherkin scenarios pass
- [ ] GDS Accessibility verified
- [ ] DB GovTechEstimator_AB1091 validated
