# AB#1054C — Rule & AI Governance Auditor (POST /api/estimates/{id}/raci/audit)
- **Priority**: P1 | **Sponsor**: Assurance Lead | **Status**: Ready | **Refiner Status**: COMPLETED | **Base Branch**: `epic/AB-1054-raci`
- **Scope**: `src/Pricing.Application`, `src/Pricing.Api`, `src/client` (`raci.html`, `raci.scss`), `tests/Pricing.Tests`
- **RBAC**: `Raci.Audit` (Allowed: `BidViewer`, `DeliveryManager`, `CommercialDirector`)
- **Localization**: `en-GB`, `cy-GB`, `gd-GB` required for all UI text, labels, and AI advisory summaries.
- **Responsive**: `375x812` mobile reflow required with no horizontal overflow.

## Behavioral Gherkin Scenarios

    Feature: Deterministic RACI Rules and AI Governance Advisory

      Scenario: Auditor flags missing Accountable (A) and 0-day unallocated roles
        Given a RACI matrix has a deliverable missing Accountable (A) and a role with 0 allocated days
        When the user clicks "Run RACI & AI Audit"
        Then an accessible left-aligned GOV.UK inset panel (UI-16) scrolls into view displaying Status Warning, bulleted findings with spaced tags, and an AI Governance Summary

      Scenario: Auditor returns Empty/Warning outcome for empty RACI matrix
        Given the estimate contains no deliverables or assigned roles
        When the user clicks "Run RACI & AI Audit"
        Then an accessible left-aligned GOV.UK inset panel displays Status Empty/Warning, alerting "No deliverables to audit", and provides localized guidance on how to begin allocation

      Scenario: Complete RACI matrix with allocated roles passes audit cleanly
        Given all 5 mandatory GDS deliverables have an Accountable (A) owner and all assigned roles have >0 allocated days
        When the user clicks "Run RACI & AI Audit"
        Then the audit panel displays Status Passed with zero governance warnings

      Scenario: Audit fails with 400 Bad Request for malformed RACI matrix data
        Given the estimate RACI matrix data is structurally invalid (e.g. invalid role ID)
        When the user clicks "Run RACI & AI Audit"
        Then a localized GOV.UK error summary banner displays "Audit failed: Invalid RACI data provided."

      Scenario: Audit forbidden with 403 for unauthorized persona
        Given the active persona does not have Raci.Audit permission
        When the user clicks "Run RACI & AI Audit"
        Then a localized GOV.UK error banner displays "Action forbidden: Insufficient permissions."

      Scenario: Audit conflicts with 409 when estimate is locked
        Given the estimate is locked against further modifications
        When the user clicks "Run RACI & AI Audit"
        Then a localized GOV.UK error banner displays "Audit failed: Cannot audit a locked estimate."

## Approved Design & Mockup Reference
- **Global Design System:** specs/design/DESIGN-SYSTEM.md (_design-tokens.scss + components.css)
- **Approved UI Mockup:** specs/mockups/wave2-raci-auditor.html (**Concept 2**: Compact RACI Ledger + Single Top Assignment Bar + Multi-Role R/C/I Chips + Single A + Dynamic /api/roles + Live AI Governance Auditor; NO bulk-fill Accountable; see specs/mockups/MOCKUP-DECISIONS.md)

