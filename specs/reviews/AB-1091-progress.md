1: Working Hypothesis: Implement unique estimate titles by adding a DB index and a service-level check that returns HTTP 409 Conflict with a suggested version title.
2: Files Changed: None yet.
3: Passing build/test counts: 0/0.
4: Remaining steps:
5: - [ ] Add EF Core migration for unique title index.
6: - [ ] Implement `DuplicateTitleException` and `EstimateService` validation.
7: - [ ] Update `EstimatesController` or `GlobalExceptionHandler` (already seems to have some logic).
8: - [ ] Update Angular UI.
9: - [ ] Write E2E walkthrough test.
10: - [ ] Create review pack.
