# Project Overrides: GovTech Pricing Estimator
Inherits global standards from `~/.config/opencode/AGENTS.md` and `~/.config/opencode/standards/*.md`.

## Solution Topology & Blast-Radius Overrides
- `src/Pricing.Domain`: Pure C# domain models and `PricingCalculator`.
- `src/Pricing.Application`: Use-case services and DTOs.
- `src/Pricing.Infrastructure`: EF Core `EstimatorDbContext` targeting SQL Server 2025 (`Server=localhost;Database=GovTechEstimator;Trusted_Connection=True;TrustServerCertificate=True`).
- `src/Pricing.Api`: Thin ASP.NET Core controllers.
- `src/client`: Angular SPA (`http://localhost:4200`).
