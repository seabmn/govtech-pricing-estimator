# AB#1053 — Commercial Model Toggle (T&M vs. Fixed Price Risk & Margin)
- **Priority**: P1 | **Sponsor**: Bid Lead | **Status**: Ready (Depends on `AB#1050`)
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`
## Requirements
1. Support two explicit commercial engagement models on `Estimate` (`CommercialModel`: `TimeAndMaterials` vs. `FixedPrice`):
   - **Time & Materials (T&M)**: Contingency is locked to `0.00%` (delivery risk sits with client); displays clean T&M rate summary.
   - **Fixed Price**: Requires delivery risk contingency (`10.00%`–`35.00%` selectable via risk factors: SC/DV Clearance, Legacy Integration, Hard Milestone Penalties) and clearly articulates **Unadjusted Base Price**, **Risk Contingency Buffer (£)**, and **Risk-Adjusted Expected Margin**.
2. Persist `CommercialModel` in SQL Server 2025 via EF Core migration, expose in API DTOs, and render an accessible GOV.UK radio group in `/builder` (localized in `en-GB`, `cy-GB`, `gd-GB`).
## Acceptance Criteria
- Switching to T&M zeroes contingency deterministically in `PricingCalculator`; switching to Fixed Price requires contingency >= 10%.
- xUnit + Playwright + `axe-core` tests pass with 0 violations.
