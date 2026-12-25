# Change Request: AB#1044 — SQL Server Seeded Reference Data & REST Lookup Endpoints
- **Work Item**: Azure DevOps Story `AB#1044`
- **Scope**: `src/Pricing.Infrastructure` + `src/Pricing.Api` + `src/client` + `tests/Pricing.Tests`
## Requirements
1. Persist `RoleRates` (Junior Dev £450, Senior Dev £650, Principal Architect £850, Delivery Lead £750) and `Workstreams` (Discovery, Alpha, Beta, Live with sort order) in SQL Server 2025 via EF Core entities (`RoleRateEntity`, `WorkstreamEntity`), a new EF Core migration applied to `GovTechEstimator`, and an idempotent database seeder on startup (including 2 realistic sample GovTech estimates if the `Estimates` table is empty).
2. Expose `GET /api/roles` and `GET /api/workstreams` from SQL Server via `Pricing.Api`, and remove all hardcoded role/workstream/dummy estimate arrays from `src/client` so Angular fetches everything via `HttpClient`.
3. Update xUnit tests and Playwright E2E tests (`UI-10`) and generate `specs/reviews/AB-1044-review-pack.md`.
