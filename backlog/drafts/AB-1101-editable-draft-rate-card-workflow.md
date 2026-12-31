# AB#1101 — Editable Draft SFIA Rate Card Rates & Publish Lock Workflow (`/rate-card`)

- **Priority**: P2 | **Sponsor**: Commercial Director | **Status**: Ready
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`

## Requirements
1. **Editable Draft State**: Allow `CommercialDirector` (`RateCards.Edit = true`) to create an **Editable Draft** rate card version (`IsLocked = false`).
2. **Inline Editing**: Enable inline editing of SFIA role day rates (`PUT /api/rate-card-versions/{id}/rates`).
3. **Lock & Publish**: Provide an explicit **"Lock & Publish Rate Card"** action (`POST /api/rate-card-versions/{id}/publish`) to transition version to `IsLocked = true` (immutable).
4. **RBAC Enforcement**: 
    - `CommercialDirector`: Authorized (`RateCards.Edit`, `RateCards.Publish`).
    - `BidViewer`, `DeliveryManager`: Forbidden (`403 Forbidden` on `PUT`/`POST`).
5. **Localization**: Fully localized UI (`en-GB`, `cy-GB`, `gd-GB`) for all labels, banners, and buttons.
6. **Mobile Reflow**: Responsive `375x812` design with zero horizontal overflow.
7. **Accessibility (WCAG 2.2 AA)**: Zero `@axe-core/playwright` accessibility violations across all routes and viewports (`1280x800` and `375x812`), including screen reader support for all interactive elements and error notifications.

## Acceptance Criteria & Gherkin Scenarios
- **Accessibility Gate**: All UI components must pass `@axe-core/playwright` audits for WCAG 2.2 AA compliance.
- **RBAC Granularity**: `RateCards.Edit`, `RateCards.Publish`.

### Scenario: Successfully Edit & Publish Rate Card
**Given** the user is a `CommercialDirector`
**And** the rate card version `{id}` is in draft state (`IsLocked = false`)
**When** the user updates a day rate and clicks "Lock & Publish"
**Then** the API returns `200 OK`
**And** the rate card version `{id}` status is `IsLocked = true`
**And** the UI reflects the locked state and passes WCAG 2.2 AA accessibility check

### Scenario: Attempt Publish on Invalid/Empty Rate Card
**Given** the user is a `CommercialDirector`
**And** the rate card version `{id}` has missing required role rates
**When** the user clicks "Lock & Publish"
**Then** the API returns `400 Bad Request`
**And** the UI displays localized validation warnings accessible to screen readers

### Scenario: Attempt Edit on Locked Rate Card
**Given** the user is a `CommercialDirector`
**And** the rate card version `{id}` is locked (`IsLocked = true`)
**When** the user attempts to update a day rate
**Then** the API returns `409 Conflict`
**And** the UI displays a localized error notification adhering to WCAG 2.2 AA

### Scenario: Unauthorized Edit Attempt
**Given** the user is a `BidViewer` or `DeliveryManager`
**When** the user attempts to update a day rate
**Then** the API returns `403 Forbidden`
**And** the UI prevents the action and displays a localized forbidden banner
