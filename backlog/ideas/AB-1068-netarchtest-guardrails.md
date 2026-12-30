# AB#1068 — Automated Clean Architecture & Schema-Drift Guardrails (NetArchTest)
- **Priority**: P1 | **Sponsor**: Principal Architect | **Status**: Ready
- **Scope**: `tests/Pricing.Tests` (`ArchitectureTests.cs`, `Pricing.Tests.csproj`)
## Requirements
1. Add `NetArchTest.Rules` to `tests/Pricing.Tests/Pricing.Tests.csproj`.
2. Enforce strict Clean Architecture rules in `ArchitectureTests.cs`:
   - `Pricing.Domain` must have zero dependencies on `Application`, `Infrastructure`, `Api`, or `Microsoft.EntityFrameworkCore`.
   - `Pricing.Application` must have zero dependencies on `Infrastructure`, `Api`, or `Microsoft.EntityFrameworkCore`.
   - `Pricing.Api` controllers must have zero direct dependency on `Microsoft.EntityFrameworkCore` or `EstimatorDbContext`, and all public async controller/service methods must accept a `CancellationToken`.
   - All classes in `Pricing.Domain` ending in `Exception` must inherit from `DomainException`.
3. Add an automated EF Core model-drift test verifying `EstimatorDbContext` has zero pending unmigrated model changes (`!db.Database.HasPendingModelChanges()`).
4. Verify `dotnet build GovTechEstimator.slnx --warnaserror` and `dotnet test tests/Pricing.Tests/Pricing.Tests.csproj` pass 100%, and write `specs/reviews/AB-1068-review-pack.md`.

