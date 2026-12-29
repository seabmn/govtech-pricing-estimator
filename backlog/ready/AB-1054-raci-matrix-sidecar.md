# AB#1054 Ã¢â‚¬â€ Structured GovTech RACI Matrix + Rule & AI Sidecar Auditor
- **Priority**: P2 | **Sponsor**: Assurance Lead | **Status**: Ready
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`
## Requirements
1. Add a new routed page `/raci` (**RACI & Governance**) in `app.routes.ts` and the primary GOV.UK navigation bar (localized in `en-GB`, `cy-GB`, `gd-GB`).
2. Provide a drag-and-drop (plus keyboard `+ Add` accessible button) catalog of standard GovTech deliverables (*Discovery Findings Report*, *DPIA & Security Accreditation*, *Alpha Prototype*, *Beta GDS Service Assessment*, *Live Service Transition*) where each row assigns **R** (Responsible), **A** (Accountable), **C** (Consulted), and **I** (Informed) globally across the Estimate as a whole (across all SFIA roles allocated anywhere in the estimate) and persists to SQL Server 2025.
3. Build a **RACI Sidecar Auditor** (`POST /api/estimates/{id}/raci/audit`) backed by deterministic domain rules + optional AI review that flags missing `Accountable (A)`, duplicate `A`s, roles assigned `R`/`A` with `0` allocated days, and missing mandatory GovTech deliverables.
3. **GDS Layout & Visual Polish on `/raci` (`image_bGZofQ.png`)**:
   - Wrap the action buttons in `<div class="govuk-button-group">` and change **Run RACI & AI Audit** from `govuk-button--warning` (red) to `govuk-button--secondary` (grey).
   - Put the `Mandatory GDS Deliverables` hint text inside a proper `<div class="govuk-hint">` above `<select class="govuk-select">` inside a `.govuk-form-group` so they do not collide horizontally.
   - Prevent input text clipping (`DPIA & Security A...`, `Principal Archite...`) by widening the Deliverable column and using `<select class="govuk-select">` dropdowns populated from the seeded SFIA roles for R/A/C/I assignments.

## First-Pass Verification Artifacts (AB-1054)
- **E2E Spec**: `src/client/e2e/ab-1054-walkthrough.spec.ts` (run via `npx playwright test e2e/ab-1054-walkthrough.spec.ts` only; include `data-testid="e2e-caption"` step overlays with 2500ms holds).
- **Screenshots**: `specs/reviews/assets/AB-1054.webm` and `specs/reviews/assets/AB-1054.webm`.
- **Video**: `specs/reviews/videos/ab-1054.webm` (single self-contained walkthrough video for AB-1054 only).
- **Review Pack**: `specs/reviews/AB-1054-review-pack.md` containing `git diff --stat master`, 3-Outcome test proof, and working relative links to all 3 media artifacts.


## Behavioral Gherkin Scenarios

    Feature: Structured GovTech RACI Matrix and Sidecar Governance Auditor

      Scenario: Delivery Manager assigns RACI roles across mandatory GDS deliverables and saves to SQL Server
        Given the active persona is "DeliveryManager" and locale is "en-GB"
        And a saved estimate exists in SQL Server
        When the user opens "/raci" and assigns "Principal Architect" as Accountable (A) and "Senior Dev" as Responsible (R)
        And clicks "Save RACI Matrix"
        Then the RACI matrix persists in SQL Server and displays a green GOV.UK success banner

      Scenario: RACI Sidecar Auditor flags missing Accountable role and unallocated role warnings
        Given a RACI matrix has a deliverable missing an Accountable (A) assignment
        When the user clicks "Run RACI & AI Audit" (POST "/api/estimates/{id}/raci/audit")
        Then an accessible GOV.UK audit findings panel renders listing the missing Accountable (A) governance issue

      Scenario: BidViewer cannot save RACI matrix changes (403 Forbidden)
        Given the active persona is "BidViewer"
        When they attempt to save RACI matrix assignments
        Then the API rejects the mutation with HTTP 403 Forbidden and displays a GOV.UK error banner
## Visual Review Remediation (From Human Walkthrough Inspection â€” Do Not Merge Until Fixed)
1. **Standalone Estimate Selector on `/raci`**: Render an accessible `<select class="govuk-select" id="raci-estimate-select">` with a visible `<label class="govuk-label" for="raci-estimate-select">` at the top of `/raci` populated from `state.savedEstimates()`, automatically selecting the current or latest saved estimate so opening `/raci` directly never shows a dead-end warning.
2. **Eliminate Input & Dropdown Text Clipping**: Give the Deliverable input `min-width: 240px` and R/A/C/I `<select>` dropdowns `min-width: 170px` (with horizontal table scroll wrapper if needed at `1280px`) so `Beta GDS Service Assessment`, `DPIA & Security Accreditation`, and `Delivery / Project Manager` display in full without truncation.
3. **Scroll Banners & Audit Panel Into View in `ab-1054-walkthrough.spec.ts`**: Call `scrollIntoViewIfNeeded()` on `.govuk-notification-banner--success`, the `RACI Audit & AI Sidecar Review Results` panel, and `.govuk-notification-banner--error` before holding captions so every banner and audit finding row is clearly visible inside the `.webm` video frame.4. **Canonical Role Alias & Default Blank Assignments**: Normalize `"Delivery Lead"` to `"Delivery / Project Manager"` in `EstimateService` RACI audit checks so aliases never trigger false `0 allocated days` warnings, and initialize new RACI rows with blank (`""` / `-- Select Role --`) dropdowns rather than pre-selecting unallocated roles.
5. **Vertical Scrollbar, Disambiguated Selector & Read-Only UX (`UI-15`)**: Ensure `/raci` scrolls vertically (`overflow-y: auto`), pre-selects the active/newest estimate formatted as `Title — £GrossTotal (dd MMM HH:mm)`, localizes `-- Select Role --` + role names + placeholder across `en-GB`/`cy-GB`/`gd-GB`, hides `Save`/`+ Add`/`Remove` for `BidViewer` with a `govuk-inset-text` read-only notice, and provides a `Discard changes` button.