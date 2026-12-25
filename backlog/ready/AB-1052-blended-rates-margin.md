# AB#1052 — Blended Rate Cards, Supplier Cost vs. Sell Rate & Margin Sandbox
- **Priority**: P1 | **Sponsor**: Commercial Director | **Status**: Ready (Depends on `AB#1050`)
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`
## Requirements
1. Extend role pricing in `Pricing.Domain` (`RoleRates` & `PricingCalculator`) and SQL Server 2025 so every role tracks both **Internal Cost Rate (£/day)** (cost to supplier) and **Customer Sell Rate (£/day)**, plus optional **Blended Customer Day Rate** mode.
2. Compute exact `TotalInternalCost`, `GrossMarginAmount` (`NetRevenue - TotalInternalCost`), and `GrossMarginPercent` (`decimal`, rounded `MidpointRounding.AwayFromZero`) in `EstimateBreakdown`.
3. Add an interactive **Blended Rate & Margin Sandbox** panel on `/builder` showing live £ and % margin, target minimum margin threshold (e.g., `25%` amber/red warning if breached), and one-click "Simulate Swap (Senior -> Junior)" so estimators can test role permutations to hit required margin.
## Acceptance Criteria
- Golden xUnit tests verify internal cost, blended sell rate, margin £, and margin % to the penny.
- Breach of target margin threshold displays an accessible GDS warning banner (`aria-live="polite"`).
- Localized across `en-GB`, `cy-GB`, and `gd-GB` with zero `axe-core` violations.
