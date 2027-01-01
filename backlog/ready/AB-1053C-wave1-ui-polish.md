# AB#1053C -- Wave 1 Commercial Model, Payment Milestones, Error Sanitization & Re-Price UX Polish
**Refiner Status**: READY FOR PO APPROVAL
- **Priority**: P2 | **Sponsor**: Commercial Director & Bid Lead | **Status**: Ready | **Base Branch**: `epic/AB-1052-commercial-core`
- **Scope**: `src/client` (`cost-summary.html`, `cost-summary.ts`, `estimates.html`, `pricing-state.service.ts`, `i18n.ts`, `e2e/ab-1053c-walkthrough.spec.ts`)

## Concrete Fixes Required (From Live Video Review of Wave 1)
1. **Mutually Exclusive Commercial Model Radios (`cost-summary.html`):** Ensure `Fixed Price` and `Time & Materials` radio inputs share `name="commercialModel"` and bind cleanly to `state.commercialModel()` so selecting one immediately deselects the other.
2. **Expandable Payment Milestones Schedule (`cost-summary.html` & `pricing-state.service.ts`):** When `Enable Payment Milestones` is checked (on Fixed Price estimates; disabled on Time & Materials), render an accessible milestone breakdown list/table (e.g. Discovery 20%, Alpha 30%, Beta 30%, Live 20% calculating exact GBP amounts from `grossTotal`) with `375x812` mobile reflow.
3. **Sanitized GDS Error Banners (`pricing-state.service.ts`):** Never surface raw Angular `HttpErrorResponse` strings (`Http failure response for http://127.0.0.1:...`) in `notificationService.show('error', ...)`. Map HTTP `403` to a localized permission message and `500`/network failures to a clean localized server error message.
4. **Read-Only `BidViewer` Security Trimming on Re-Price (`estimates.html` & `builder.html`):** Hide `Clone & Re-price` when `!state.currentPersonaObj().canRePrice` (`UI-15`), and display a clear localized variance summary (`Previous Rate Card vs. Latest Rate Card`) when repricing succeeds.

## Behavioral Gherkin Scenarios

    Feature: Wave 1 Commercial Model, Payment Milestones & Clean GDS Error Handling

      Scenario: User toggles Commercial Model radios exclusively and expands Payment Milestones
        Given the active persona is "CommercialDirector" on "/builder" in "en-GB"
        When the user selects "Time & Materials" and then selects "Fixed Price" and enables "Payment Milestones"
        Then only one Commercial Model radio is checked at a time
        And the Payment Milestones schedule renders with calculated GBP amounts

      Scenario: BidViewer sees read-only UI with Clone & Re-price hidden (Empty/Warning & UI-15)
        Given the active persona is "BidViewer"
        When viewing "/estimates" and "/builder"
        Then "Clone & Re-price" buttons are hidden

      Scenario: HTTP 403 and 500 errors render clean localized GDS banners without raw URLs
        Given the API returns HTTP 403 or HTTP 500 when saving an estimate
        When the user clicks "Save Estimate"
        Then the GOV.UK error banner displays a clean localized message without "Http failure response" or "127.0.0.1"

## Approved Design & Mockup Reference
- **Global Design System:** specs/design/DESIGN-SYSTEM.md
- **Approved UI Mockup:** specs/mockups/wave1-commercial-margin.html (Variant B)
