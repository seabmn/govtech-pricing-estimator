# AB#1100 — Re-Price / Upgrade Existing Estimate Onto Latest Rate Card Version
- **Priority**: P2 | **Sponsor**: Commercial Director & Bid Lead | **Status**: Idea
- **Scope**: `src/Pricing.Application`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`

## Requirements
### 1. Functional Requirements
- **Repricing Endpoint**: Expose `POST /api/estimates/{id}/reprice-latest`.
- **UI Trigger**: Add "Clone & Re-Price to Latest Rate Card" button on `/estimates` and `/builder`.
- **Operation**: Clones existing workstream allocations, recalculates all line items and totals using the latest `RateCardVersion` SFIA day rates.
- **Summary**: Display side-by-side before/after variance summary (`Previous Rate Card vs. Latest Rate Card`) within a GOV.UK confirmation banner after processing.

### 2. Granular RBAC (`Resource.Action`)
- **Permissions**: `Estimates.RePrice` required for the target estimate.
- **Persona Mapping**:
  - `BidViewer`: No access.
  - `DeliveryManager`: Allowed if they own the estimate (or `Estimates.RePrice` allowed).
  - `CommercialDirector`: Allowed.

### 3. Localization & Responsive (`375x812`)
- **i18n**: All UI labels, buttons, banners, and variance summary tables must support `en-GB`, `cy-GB`, and `gd-GB`.
- **Responsive**: Ensure the reprice summary banner and UI elements reflow correctly for `375x812` mobile viewports with no horizontal overflow.

### 4. Gherkin Scenarios
#### Valid
- **Scenario**: Successful reprice to latest rate card version.
- **Given** an existing estimate `E1` using rate card `v1.0`.
- **And** a new rate card `v1.1` is published.
- **When** I trigger "Clone & Re-Price" on estimate `E1`.
- **Then** the estimate is updated to `v1.1`.
- **And** a success notification displays the variance summary in `en-GB`.

#### Empty/Warning
- **Scenario**: Estimate already on latest rate card.
- **Given** an existing estimate `E1` using latest rate card `v1.1`.
- **When** I attempt to trigger "Clone & Re-Price" on estimate `E1`.
- **Then** the action is disabled or shows a "Already on latest rate card" warning banner.

#### 400/403/409
- **Scenario**: Forbidden action (insufficient permissions).
- **Given** the active persona is `BidViewer`.
- **When** I access an estimate `E1`.
- **Then** the "Clone & Re-Price" button is hidden.
- **And** a `403 Forbidden` response is returned if the API is called directly.

- **Scenario**: Conflict (Estimate locked).
- **Given** an estimate `E1` is locked.
- **When** I trigger "Clone & Re-Price" on estimate `E1`.
- **Then** a `409 Conflict` error is returned.

### 5. Verification Gate
- **Unit/Integration**: xUnit tests in `Pricing.Tests` verifying `IRateCardService` logic for allocations re-calculation and version mapping.
- **E2E**: Playwright E2E tests verifying:
  - Button visibility per persona.
  - Successful re-price action.
  - 403 Forbidden enforcement.
  - 409 Conflict enforcement.
  - Localization (`en-GB`, `cy-GB`, `gd-GB`) and mobile reflow.
- **A11y**: Zero `@axe-core/playwright` violations.
