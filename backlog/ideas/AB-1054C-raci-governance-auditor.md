# AB#1054C — Rule & AI Governance Auditor (POST /api/estimates/{id}/raci/audit)
- **Priority**: P1 | **Sponsor**: Assurance Lead | **Status**: Ready | **Base Branch**: `epic/AB-1054-raci`
- **Scope**: `src/Pricing.Application`, `src/Pricing.Api`, `src/client` (`raci.html`, `raci.scss`), `tests/Pricing.Tests`

## Behavioral Gherkin Scenarios

    Feature: Deterministic RACI Rules and AI Governance Advisory

      Scenario: Auditor flags missing Accountable (A) and 0-day unallocated roles (normalizing Delivery Lead alias)
        Given a RACI matrix has a deliverable missing Accountable (A) and a role with 0 allocated days in the estimate
        When the user clicks "Run RACI & AI Audit"
        Then an accessible left-aligned GOV.UK inset panel (UI-16) scrolls into view displaying Status Warning, bulleted findings with spaced tags, and an AI Governance Summary (calling GEMINI_API_KEY/AZURE_OPENAI_API_KEY when set or rich rule-derived advisory offline)

      Scenario: Complete RACI matrix with allocated roles passes audit cleanly
        Given all 5 mandatory GDS deliverables have an Accountable (A) owner and all assigned roles have >0 allocated days
        When the user clicks "Run RACI & AI Audit"
        Then the audit panel displays Status Passed with zero governance warnings

## Approved Design & Mockup Reference
- **Global Design System:** specs/design/DESIGN-SYSTEM.md (_design-tokens.scss + components.css)
- **Approved UI Mockup:** specs/mockups/wave2-raci-auditor.html (**Concept 2**: Compact RACI Ledger + Single Top Assignment Bar + Multi-Role R/C/I Chips + Single A + Dynamic /api/roles + Live AI Governance Auditor; NO bulk-fill Accountable; see specs/mockups/MOCKUP-DECISIONS.md)

