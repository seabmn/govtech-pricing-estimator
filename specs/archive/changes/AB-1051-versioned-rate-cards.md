# Change Request: AB#1051 — Versioned & Immutable Rate Card Datasets
- **Work Item**: Azure DevOps Story `AB#1051`
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`

## Requirements
1. Introduce `RateCardVersion` (`Id`, `VersionLabel` e.g. `v1.0`, `EffectiveFromUtc`, `DefaultAnnualUpliftPercent`, `IsLocked`, `CreatedByPersona`) in SQL Server 2025 via EF Core migration (`AddVersionedRateCards`), linking `RoleRate` rows and `Estimate` rows to a specific `RateCardVersionId`.
2. Enforce immutability in `Pricing.Domain` & `Pricing.Application`: once any `Estimate` references a `RateCardVersionId` (or once locked), its day rates and uplift settings cannot be modified or deleted (`409 Conflict` `ProblemDetails`).
3. Restrict publishing a new Rate Card Version (`POST /api/rate-card-versions` cloning current rates into `v1.1`, `v1.2`, etc.) strictly to `CommercialDirector` (`CanEditRateCard == true`), enforced both on API (`403 Forbidden`) and in `/rate-card` UI.
4. Display the locked Rate Card Version badge (`v1.0`) on every estimate in `/builder` and `/estimates`, localized across `en-GB`, `cy-GB`, and `gd-GB`.
