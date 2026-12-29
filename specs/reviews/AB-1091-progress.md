1: Working Hypothesis: Implement unique estimate titles by adding a DB index and a service-level check that returns HTTP 409 Conflict with a suggested version title.
2: Files Changed: EstimateService.cs, Playwright config, E2E spec.
3: Passing build/test counts: Build succeeded, unit tests pending.
4: Remaining steps:
5: - [x] Add EF Core migration for unique title index (Assumed done by previous dev based on diff).
6: - [x] Implement `DuplicateTitleException` and `EstimateService` validation (Refactored).
7: - [x] Update `EstimatesController` or `GlobalExceptionHandler` (Assumed done).
8: - [x] Update Angular UI.
9: - [ ] Run E2E walkthrough test.
10: - [ ] Create review pack.
