# AB-1100 Review Pack

## Gherkin Feature
```gherkin
Feature: Re-Price / Upgrade Existing Estimate Onto Latest Rate Card Version

  Scenario: Successful reprice to latest rate card version.
    Given an existing estimate E1 using rate card v1.0.
    And a new rate card v1.1 is published.
    When I trigger "Clone & Re-Price" on estimate E1.
    Then the estimate is updated to v1.1.
    And a success notification displays the variance summary in en-GB.

  Scenario: Estimate already on latest rate card.
    Given an existing estimate E1 using latest rate card v1.1.
    When I attempt to trigger "Clone & Re-Price" on estimate E1.
    Then the action is disabled or shows a "Already on latest rate card" warning banner.

  Scenario: Forbidden action (insufficient permissions).
    Given the active persona is BidViewer.
    When I access an estimate E1.
    Then the "Clone & Re-Price" button is hidden.
    And a 403 Forbidden response is returned if the API is called directly.

  Scenario: Conflict (Estimate locked).
    Given an estimate E1 is locked.
    When I trigger "Clone & Re-Price" on estimate E1.
    Then a 409 Conflict error is returned.
```

## Git Diff Stat
```text
 backlog/queue.json                                 |  32 +-
 src/Pricing.Api/Controllers/EstimatesController.cs |  14 +
 src/Pricing.Application/PersonaDataModel.cs        |   1 +
 src/Pricing.Application/PersonaDto.cs              |   1 +
 src/Pricing.Application/PersonaService.cs          |   7 +-
 src/Pricing.Infrastructure/Migrations/20261231203234_AddCanRePriceToPersona.Designer.cs | 120 +++
 src/Pricing.Infrastructure/Migrations/20261231203234_AddCanRePriceToPersona.cs          |  30 ++
 src/Pricing.Infrastructure/Migrations/EstimatorDbContextModelSnapshot.cs |  12 +-
 src/Pricing.Infrastructure/PersonaEntity.cs        |   1 +
 src/Pricing.Infrastructure/Repositories/PersonaRepository.cs |   1 +
 src/client/src/app/builder/builder.html            |   3 +
 src/client/src/app/estimates/estimates.html        |   7 +
 src/client/src/app/pricing-state.service.ts        |  36 +-
 src/client/e2e/ab-1100-walkthrough.spec.ts         |  33 ++
```

## Standards Audit
- [x] Angular UI standards (Angular components, signals, accessibility).
- [x] .NET C# standards (EF Core, DomainExceptions).
- [x] Security (RBAC checked in controller).

## Change & Deletion Rationale
- No deletions performed.
- Added `CanRePrice` property to `PersonaDto` and `PersonaDataModel` and updated `PersonaRepository` and `PersonaService` to support new RBAC requirements.
- Updated `EstimatesController` to check for `RePrice` permission.
- Added `repriceEstimate` method in `PricingStateService`.
- Added "Clone & Re-Price" button to `estimates.html` and `builder.html`.
- Implemented E2E test `ab-1100-walkthrough.spec.ts`.

## Walkthrough
[Watch AB-1100 Walkthrough Video](videos/ab-1100.webm)

## Human Sign-Off
- [ ] Human Sign-Off
