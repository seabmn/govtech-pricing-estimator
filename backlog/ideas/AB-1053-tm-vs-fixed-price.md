# AB#1053 — Commercial Model Toggle (T&M vs. Fixed Price Risk & Margin)
- **Priority**: P1 | **Sponsor**: Bid Lead | **Status**: Ready
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`
## Requirements
1. Support two explicit commercial engagement models on `Estimate` (`CommercialModel`: `TimeAndMaterials` vs. `FixedPrice`):
   - **Time & Materials (T&M)**: Contingency is locked to `0.00%` (delivery risk sits with client); displays clean T&M rate summary.
   - **Fixed Price**: Requires delivery risk contingency (`10.00%`–`35.00%` selectable via risk factors: SC/DV Clearance, Legacy Integration, Hard Milestone Penalties) and clearly articulates **Unadjusted Base Price**, **Risk Contingency Buffer (£)**, and **Risk-Adjusted Expected Margin**.
2. Persist `CommercialModel` in SQL Server 2025 via EF Core migration, expose in API DTOs, and render an accessible GOV.UK radio group in `/builder` (localized in `en-GB`, `cy-GB`, `gd-GB`).

## Remediation & Missing Test Coverage (From Live Review — Do Not Merge Until Fixed)
1. **Restore Missing Fixed Price Summary & Save Button**: In live testing (`image_yzico7.png`), switching to **Fixed Price** hides `Unadjusted Base Price`, `Risk Contingency Buffer (£)`, `Net Total`, `VAT`, `Gross Total`, and `Save Estimate`. Keep all summary rows and the Save button visible and bound in both `TimeAndMaterials` and `FixedPrice` modes.
2. **Mandatory Playwright E2E Numeric Recalculation Tests (`ANG-08`)**:
   - Allocate 10 Senior Dev days (£6,500.00 base) in `TimeAndMaterials` -> assert `Gross Total` is visible and equals `£7,800.00` (0% contingency + 20% VAT).
   - Switch to `FixedPrice` (default 10% contingency) -> assert `Gross Total` remains visible and updates to `£8,580.00`.
   - Tick **SC/DV Clearance (+5%)** -> assert `Contingency %` updates to `15` and `Gross Total` updates to `£8,970.00`.
   - Tick **Legacy Integration (+10%)** -> assert `Contingency %` updates to `25` and `Gross Total` updates to `£9,750.00`.

## First-Pass Verification Artifacts (AB-1053)
- **E2E Spec**: `src/client/e2e/ab-1053-walkthrough.spec.ts` (run via `npx playwright test e2e/ab-1053-walkthrough.spec.ts` only; include `data-testid="e2e-caption"` step overlays with 2500ms holds).
- **Screenshots**: `specs/reviews/assets/AB-1053.webm` and `specs/reviews/assets/AB-1053.webm`.
- **Video**: `specs/reviews/videos/ab-1053.webm` (single self-contained walkthrough video for AB-1053 only).
- **Review Pack**: `specs/reviews/AB-1053-review-pack.md` containing `git diff --stat master`, 3-Outcome test proof, and working relative links to all 3 media artifacts.


## Approved Design & Mockup Reference
- **Global Design System:** specs/design/DESIGN-SYSTEM.md (_design-tokens.scss + components.css)
- **Approved UI Mockup:** specs/mockups/wave1-commercial-margin.html (**Variant B**: Expandable Phase Accordions + Optional Payment Milestones Toggle + Grand Summary Footer; see specs/mockups/MOCKUP-DECISIONS.md)

