Working Hypothesis: Implement unique estimate titles by adding a DB index and a service-level check that returns HTTP 409 Conflict with a suggested version title.
Files Changed: EstimateService.cs, EstimatorDbContext.cs, DuplicateTitleException.cs, migration AddUniqueConstraintToEstimateTitle, pricing-state.service.ts, ab-1091-walkthrough.spec.ts.
Passing build/test counts: Build succeeded (0 warnings), unit tests passing (24/24), E2E walkthrough tests passing (3/3 with zero axe violations).
Remaining steps:
- [x] Add EF Core migration for unique title index
- [x] Implement `DuplicateTitleException` and `EstimateService` validation
- [x] Update `EstimatesController` or `GlobalExceptionHandler`
- [x] Update Angular UI
- [x] Run E2E walkthrough test with Axe-Core accessibility & frame capture
- [x] Create review pack
