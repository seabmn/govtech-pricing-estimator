# Solution Rules (GovTech Pricing Estimator)

## Architecture & Blast-Radius Boundaries
- `src/Pricing.Domain`: Pure C# domain models and pricing rules ONLY. Zero NuGet dependencies, zero EF Core, zero HTTP types. All monetary values MUST use `decimal`.
- `src/Pricing.Application`: Use-case services and DTOs referencing only `Pricing.Domain`.
- `src/Pricing.Infrastructure`: EF Core `DbContext`, SQL Server 2025 configurations (`Server=localhost;Database=GovTechEstimator;Trusted_Connection=True;TrustServerCertificate=True`), and migrations.
- `src/Pricing.Api`: Thin ASP.NET Core controllers delegating to `Pricing.Application`.
- `src/client`: Angular SPA consuming `Pricing.Api`.
- NEVER modify files outside the project folder specified in the current task prompt.

## Mandatory Verification Gates
Before declaring any task complete, run:
1. `dotnet build GovTechEstimator.slnx --warnaserror`
2. `dotnet test tests/Pricing.Tests/Pricing.Tests.csproj`
