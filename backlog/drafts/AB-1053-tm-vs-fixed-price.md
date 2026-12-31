# AB#1053 — Commercial Model Toggle (T&M vs. Fixed Price Risk & Margin)
- **Priority**: P1 | **Sponsor**: Bid Lead | **Status**: Ready
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`

## Requirements
1. **Commercial Model Toggle**: Support two explicit commercial engagement models on `Estimate` (`CommercialModel`: `TimeAndMaterials` vs. `FixedPrice`).
   - **Time & Materials (T&M)**: Contingency locked to `0.00%`.
   - **Fixed Price**: Requires delivery risk contingency (`10.00%`–`35.00%`) selectable via risk factors (SC/DV Clearance, Legacy Integration, Hard Milestone Penalties).
2. **Data & Persistence**: Persist `CommercialModel` in SQL Server 2025.
3. **UI/UX (GOV.UK & Mobile)**: Render accessible radio group in `/builder` (`en-GB`, `cy-GB`, `gd-GB`). Ensure full responsive reflow to `375x812` mobile viewport without horizontal overflow.
4. **Summary & Navigation**: Ensure `Unadjusted Base Price`, `Risk Contingency Buffer (£)`, `Net Total`, `VAT`, `Gross Total`, and `Save Estimate` are always visible and functional in both models.

## RBAC Rules
| Persona | Resource | Action | Access |
| :--- | :--- | :--- | :--- |
| `BidViewer` | `Estimates` | `Read` | Granted |
| `DeliveryManager` | `Estimates` | `Read`, `Write` | Granted |
| `CommercialDirector`| `Estimates` | `Read`, `Write`, `Approve`| Granted |

## Gherkin Scenarios

### Feature: Commercial Model Toggle (`Estimates.Write`)
**Scenario: Valid T&M toggle**
- Given I am a `DeliveryManager`
- When I select `TimeAndMaterials`
- Then `Contingency` should be `0.00%`
- And the `Gross Total` should reflect 0% contingency

**Scenario: Warning/Empty State (Invalid Risk Factors)**
- Given I am a `DeliveryManager`
- When I select `FixedPrice` but provide no risk factors
- Then I should see a warning: "Fixed Price requires at least one contingency risk factor"

**Scenario: 403 Forbidden**
- Given I am a `BidViewer`
- When I attempt to switch `CommercialModel` to `FixedPrice`
- Then I should receive a `403 Forbidden` response

### Feature: Numeric Recalculation (`ANG-08`)
**Scenario: Valid T&M Calculation**
- Given I allocate 10 Senior Dev days (£6,500.00 base)
- When I select `TimeAndMaterials`
- Then `Gross Total` should be `£7,800.00`

**Scenario: Valid FixedPrice Calculation**
- Given I allocate 10 Senior Dev days (£6,500.00 base)
- When I select `FixedPrice` (default 10% contingency)
- Then `Gross Total` should be `£8,580.00`

**Scenario: 409 Conflict (Locked Estimate)**
- Given I attempt to update `CommercialModel` on a locked estimate
- Then I should receive a `409 Conflict` response

## Remediation & Test Coverage
1. **Restore Summary**: Fix `FixedPrice` view to persist summary rows and Save button.
2. **E2E Tests**: Implement Playwright tests for numeric recalculation scenarios above.

## Verification Artifacts
- **E2E Spec**: `src/client/e2e/ab-1053-walkthrough.spec.ts`
- **Screenshots**: `specs/reviews/assets/AB-1053.webm`
- **Video**: `specs/reviews/videos/ab-1053.webm`
- **Review Pack**: `specs/reviews/AB-1053-review-pack.md`

## Design References
- **Global Design System:** `specs/design/DESIGN-SYSTEM.md`
- **Approved UI Mockup:** `specs/mockups/wave1-commercial-margin.html`

