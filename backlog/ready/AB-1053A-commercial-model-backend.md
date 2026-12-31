### AB#1053A — Commercial Engagement Model (T&M vs. Fixed Price) Backend & Persistence
* **Priority:** P1 | **Sponsor:** Bid Lead | **Status:** Ready | **Base Branch:** epic/AB-1052-commercial-core
* **Type:** backend | **Needs AI Review:** false
* **Scope:** src/Pricing.Domain, src/Pricing.Application, src/Pricing.Infrastructure, src/Pricing.Api, tests/Pricing.Tests
#### Requirements
1. Add `CommercialModel` (`TimeAndMaterials` vs. `FixedPrice`) and selected risk factors (`SC/DV Clearance`, `Legacy Integration`, `Hard Milestone Penalties`) to `Estimate`, `EstimateDto`, `PricingCalculator`, and SQL Server 2025 EF Core migration.
2. Enforce domain invariant: `TimeAndMaterials` locks contingency to `0.00%`; `FixedPrice` requires delivery risk contingency (`10.00%` to `35.00%`) and returns `400 Bad Request` ProblemDetails if `< 10.00%` or `> 35.00%`.
3. Verify via `dotnet build --warnaserror` and xUnit tests in `tests/Pricing.Tests`.
