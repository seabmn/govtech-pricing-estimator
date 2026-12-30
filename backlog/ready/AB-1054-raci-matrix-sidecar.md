# AB#1054 — Structured GovTech RACI Matrix + Rule & AI Governance Auditor
- **Priority**: P1 | **Sponsor**: Assurance Lead | **Status**: Ready
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`

## Requirements
1. **Routed `/raci` Page & Navigation**: Add `/raci` (**RACI & Governance**) in `app.routes.ts` and the GOV.UK primary nav bar (localized in `en-GB`, `cy-GB`, `gd-GB`), with vertical page scrolling (`overflow-y: auto`), a newest-first `#raci-estimate-select` dropdown defaulting to the active/latest estimate (`Title — £GrossTotal (dd MMM HH:mm)`), and wide columns (`>= 260px` Deliverable, `>= 175px` role dropdowns) so no text clips.
2. **GDS RACI Matrix & Read-Only UX (`UI-15`)**: Support drag-and-drop plus accessible `+ Add` / `Remove` / `Discard changes` controls for standard GovTech deliverables (*Discovery Findings Report*, *DPIA & Security Accreditation*, *Alpha Prototype*, *Beta GDS Service Assessment*, *Live Service Transition*) with blank (`""` / `-- Select Role --`) initial role assignments so unallocated roles are not pre-filled. When `BidViewer` is active (`canSave == false`), hide mutating buttons (`Save`, `+ Add`, `Remove`, `Discard`), disable inputs/selects, and display a `govuk-inset-text` read-only notice.
3. **Real AI Governance Auditor (`POST /api/estimates/{id}/raci/audit`)**:
   - Run deterministic domain checks first (missing `Accountable (A)`, roles assigned with `0` allocated days after normalizing `"Delivery Lead"` -> `"Delivery / Project Manager"`, and missing mandatory GDS deliverables).
   - Call the configured LLM (`GEMINI_API_KEY` via Google AI Studio REST API or `AZURE_OPENAI_API_KEY` via `HttpClient`) when an API key is set in environment variables to generate tailored GovTech delivery-risk advice; fall back deterministically to a rich rule-derived advisory summary when offline or no API key is set (never return a hardcoded stub string).
   - Display the **RACI & AI Governance Audit Results** panel visibly below the matrix with `Status: Passed` / `Warning`, AI Governance Summary, and specific bulleted findings.

## Behavioral Gherkin Scenarios

    Feature: Structured GovTech RACI Matrix and Rule & AI Governance Auditor

      Scenario: Delivery Manager assigns RACI roles across mandatory GDS deliverables and saves to SQL Server
        Given the active persona is "DeliveryManager" and locale is "en-GB"
        And a saved estimate exists in SQL Server
        When the user opens "/raci", selects the estimate, assigns "Principal Architect" as Accountable (A) and "Senior Dev" as Responsible (R)
        And clicks "Save RACI Matrix"
        Then the RACI matrix persists in SQL Server and displays a green GOV.UK success banner

      Scenario: Rule & AI Governance Auditor flags missing Accountable role and unallocated role warnings
        Given a RACI matrix has a deliverable missing an Accountable (A) assignment
        When the user clicks "Run RACI & AI Audit" (POST "/api/estimates/{id}/raci/audit")
        Then an accessible GOV.UK audit findings panel renders listing the missing Accountable (A) governance issue and AI advisory summary

      Scenario: BidViewer sees read-only RACI view with mutating buttons hidden (UI-15)
        Given the active persona is "BidViewer"
        When the user opens "/raci"
        Then "Save RACI Matrix", "+ Add", and "Remove" buttons are hidden and a read-only GOV.UK inset notice is shown

## Live Human Review Remediation (Must Fix Before Merge)
1. **Persist Row Reordering (`SortOrder` + Accessible `Move Up` / `Move Down`)**: Add `SortOrder` (`int`) to `EstimateRaciEntity` with a non-destructive EF Core migration (`AddRaciSortOrder`), provide accessible keyboard/button `Up` / `Down` controls alongside the `☰` drag handle (`UI-02`), persist `SortOrder = index` on save, and `.OrderBy(r => r.SortOrder)` on read so row order never randomizes on save or reload.
2. **Blank `-- Select Role --` Defaults (`""`)**: Initialize all 4 columns (`R`, `A`, `C`, `I`) to `""` (`-- Select Role --`) on new estimates—never pre-filling `Principal Architect` or unmapped role names (`Delivery Lead`) that render blank `<select>` boxes.
3. **Inline `Add` Button Alignment & Wider Deliverable Column**: Set `align-items: center` and `margin-bottom: 0` on `.raci-add-row .govuk-button` so the green **Add** button aligns flush with the deliverable input, and set Deliverable input `min-width: 260px` so `Beta GDS Service Assessment` and `DPIA & Security Accreditation` never clip.
4. **Standalone `#raci-estimate-select` Dropdown**: Render a localized **Select Estimate** `<select class="govuk-select" id="raci-estimate-select">` at the top of `/raci` populated newest-first (`Title — £GrossTotal (dd MMM HH:mm)`) and pre-selecting the active/newest estimate so `/raci` never shows a dead-end warning banner.
5. **Authentic GDS Audit Results Panel (`UI-16`)**: Style the Audit Results panel with `govuk-inset-text` (`border-left: 10px solid #1d70b8` / `#f47738`, `#f3f2f1` background, `text-align: left` on all headings and bullet lists, and `margin-right: 0.5rem` after `[Warning]` badges—never centered bullets or thin black wireframe boxes).
6. **Real AI Governance Advisory**: Call `GEMINI_API_KEY` / `AZURE_OPENAI_API_KEY` when configured to generate tailored GovTech risk advice, falling back deterministically to a rule-derived advisory summary (never a hardcoded placeholder string).