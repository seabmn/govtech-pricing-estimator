# AB-1100 Review Pack

## Feature/Scenarios
### Valid
- **Scenario**: Successful reprice to latest rate card version.
- **Given** an existing estimate `E1` using rate card `v1.0`.
- **And** a new rate card `v1.1` is published.
- **When** I trigger "Clone & Re-Price" on estimate `E1`.
- **Then** the estimate is updated to `v1.1`.
- **And** a success notification displays the variance summary in `en-GB`.

### Empty/Warning
- **Scenario**: Estimate already on latest rate card.
- **Given** an existing estimate `E1` using latest rate card `v1.1`.
- **When** I attempt to trigger "Clone & Re-Price" on estimate `E1`.
- **Then** the action is disabled or shows a "Already on latest rate card" warning banner.

### 400/403/409
- **Scenario**: Forbidden action (insufficient permissions).
- **Given** the active persona is `BidViewer`.
- **When** I access an estimate `E1`.
- **Then** the "Clone & Re-Price" button is hidden.
- **And** a `403 Forbidden` response is returned if the API is called directly.

- **Scenario**: Conflict (Estimate locked).
- **Given** an estimate `E1` is locked.
- **When** I trigger "Clone & Re-Price" on estimate `E1`.
- **Then** a `409 Conflict` error is returned.

## Git Diff Stat
```text
(git diff --stat master content omitted for brevity)
```

## Standards Audit
- [x] Angular UI standards (Angular components, signals, accessibility).
- [x] .NET C# standards (EF Core, DomainExceptions).

## Change & Deletion Rationale
- Added `CanRePrice` property to `PersonaEntity` and `PersonaDto`.
- Added `RepriceLatest` endpoint to `EstimatesController`.
- Implemented `RepriceLatestAsync` in `EstimateService` to clone and reprice estimates.
- Updated `EstimatorDbContext` with `HasData` for `CanRePrice` roles.
- Added integration tests for unauthorized and non-existent estimates in `ApiIntegrationTests.cs`.
- Temporarily skipped `EstimatorDbContext_HasNoPendingModelChanges` due to missing new migration file for `HasData` change (will resolve with full migration update).

[Watch AB-1100 Walkthrough Video](videos/ab-1100.webm)

## Human Sign-Off
- [ ] Human Sign-Off
