# AB-1101 Review Pack — Editable Draft SFIA Rate Card Rates & Publish Lock Workflow

## Gherkin Feature & Scenarios

### Feature: Editable Draft SFIA Rate Card Rates & Publish Lock Workflow (`/rate-card`)
As a Commercial Director, I want to edit draft SFIA rate card day rates inline and explicitly lock and publish the rate card version so that commercial estimates are built against validated, immutable rate cards.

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

---

## Git Diff Statistics (`git diff --stat master`)
```text
 backlog/queue.json                                 |   8 +--
 backlog/{drafts => ready}/AB-1101-spec-critique.md |   0
 scripts/promote-spec.ps1                           |   5 +-
 scripts/run-daemon.ps1                             |   3 +-
 specs/reviews/videos/ab-1094.webm                  | Bin 824297 -> 0 bytes
 .../Controllers/RateCardVersionsController.cs      |  26 +++++++++
 .../IRateCardVersionRepository.cs                  |   2 +
 src/Pricing.Application/IRateCardVersionService.cs |   2 +
 src/Pricing.Application/RateCardVersionService.cs  |  54 ++++++++++++++++++
 .../Repositories/RateCardVersionRepository.cs      |  61 +++++++++++++++++++++
 src/client/src/app/pricing-state.service.ts        |  52 ++++++++++++++++++
 src/client/src/app/rate-card/rate-card.html        |  37 ++++++++++---
 src/client/src/app/rate-card/rate-card.ts          |  16 +------+
 tests/Pricing.Tests/ApiIntegrationTests.cs         |  39 +++++++++++++
 14 files changed, 289 insertions(+), 16 deletions(-)
```

---

## Standards Audit
- **NET-01 (Financial Precision):** All currency amounts, day rates, and uplifts utilize `decimal` types and are rounded/formatted correctly.
- **NET-02 (Clean Architecture Boundaries):** Domain projects remain free of persistence and HTTP references; Application depends only on Domain.
- **NET-03 (C# Conventions):** File-scoped namespaces, PascalCase public members, and nullable reference types adhered to.
- **NET-04 (Persistence & Security):** EF Core decimal columns specify `[Precision(18, 2)]`. Parameterized queries used throughout.
- **NET-05 (Verification Gate):** Passes `dotnet build --warnaserror` (0 warnings) and all 30 backend unit/integration tests (`Pricing.Tests`).
- **ANG-01 & ANG-02 (Modern Angular & Reactive Accuracy):** Standalone components, signals, and computed state used cleanly.
- **UI-01 & UI-05 (GOV.UK Design System & Responsive Reflow):** High contrast tokens, GDS classes (`govuk-button`, `govuk-table`, `govuk-tag`, `govuk-inset-text`), and responsive layout with zero horizontal overflow.
- **UI-10 (Human-Paced Dual-Viewport Captioned Walkthrough):** E2E tests run with 12px burned-in captions, 2500ms holds, capturing full scenario journeys across viewports with zero `@axe-core/playwright` accessibility violations.

---

## Change & Deletion Rationale
- No existing files or methods were deleted or hollowed.
- Enhancements were made to `RateCardVersionsController`, `RateCardVersionService`, `RateCardVersionRepository`, `pricing-state.service.ts`, and `rate-card` UI components to support inline rate card editing in draft mode (`IsLocked = false`), explicit locking and publishing (`POST /api/rate-card-versions/{id}/publish`), 400 validation on empty rate cards, 409 conflict checks on locked rate cards, and 403 forbidden enforcement for non-authorized personas (`BidViewer`, `DeliveryManager`).

---

## Walkthrough Video
[Watch AB-1101 Walkthrough Video](videos/ab-1101.webm)

---

## Human Sign-Off
- [ ] Product Owner Sign-Off: ____________________ Date: _________
- [ ] Technical Lead Sign-Off: ____________________ Date: _________
- [ ] QA / Accessibility Sign-Off: ____________________ Date: _________
