# AB#1052 — Blended Rate Cards, Supplier Cost vs. Sell Rate & Margin Sandbox
- **Priority**: P1 | **Sponsor**: Commercial Director | **Status**: Ready
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`
## Requirements
1. Extend role pricing in `Pricing.Domain` (`RoleRates` & `PricingCalculator`) and SQL Server 2025 so every role tracks both **Internal Cost Rate (£/day)** (cost to supplier) and **Customer Sell Rate (£/day)**, plus optional **Blended Customer Day Rate** mode.
2. Compute exact `TotalInternalCost`, `GrossMarginAmount` (`NetRevenue - TotalInternalCost`), and `GrossMarginPercent` (`decimal`, rounded `MidpointRounding.AwayFromZero`) in `EstimateBreakdown`.
3. Add an interactive **Blended Rate & Margin Sandbox** panel on `/builder` showing live £ and % margin, target minimum margin threshold (e.g., `25%` amber/red warning if breached), and one-click "Simulate Swap (Senior -> Junior)" so estimators can test role permutations to hit required margin.

## First-Pass Verification Artifacts (AB-1052)
- **E2E Spec**: `src/client/e2e/ab-1052-walkthrough.spec.ts` (run via `npx playwright test e2e/ab-1052-walkthrough.spec.ts` only; include `data-testid="e2e-caption"` step overlays with 800ms holds).
- **Screenshots**: `specs/reviews/assets/AB-1052-before.png` and `specs/reviews/assets/AB-1052-after.png`.
- **Video**: `specs/reviews/videos/ab-1052.webm` (single self-contained walkthrough video for AB-1052 only).
- **Review Pack**: `specs/reviews/AB-1052-review-pack.md` containing `git diff --stat master`, 3-Outcome test proof, and working relative links to all 3 media artifacts.
