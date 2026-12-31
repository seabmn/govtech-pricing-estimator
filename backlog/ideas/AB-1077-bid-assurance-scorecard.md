# AB#1077 — Automated Bid Assurance & Margin Health Scorecard (/assure)
- **Priority**: P2 | **Sponsor**: Assurance Lead | **Status**: Ready
- **Scope**: `src/Pricing.Application`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`

## Behavioral Gherkin Scenarios

    Feature: Automated Bid Assurance Scorecard

      Scenario: Assurance scorecard evaluates 8 deterministic readiness rules
        Given a Fixed Price estimate has 28% gross margin, 20% contingency, locked rate card v1.0, and complete RACI
        When the user opens "/assure" for that estimate
        Then the scorecard displays "8 / 8 Checks Passed (Ready for Submission)"
        And passes @axe-core/playwright with zero WCAG 2.2 AA violations

      Scenario: Low margin or missing RACI Accountable triggers Amber/Red assurance findings
        Given an estimate has 14% gross margin (below 25% target) and 1 deliverable missing an Accountable role
        When the user opens "/assure"
        Then both rules display Red/Amber findings with direct navigation links to fix each issue


## Approved Design & Mockup Reference
- **Global Design System:** specs/design/DESIGN-SYSTEM.md (_design-tokens.scss + components.css)
- **Approved UI Mockups:** specs/mockups/wave3-compare-assure-copilot.html (/compare + /assure) and specs/mockups/ab1084-copilot-variants.html (**Variant B** Global Slide-Over Drawer + **Variant C** Matched Archive Sources; see specs/mockups/MOCKUP-DECISIONS.md)

