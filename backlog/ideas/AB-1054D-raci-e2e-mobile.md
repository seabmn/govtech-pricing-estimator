# AB#1054D — RACI Unified Captioned Walkthrough & 375x812 Mobile Reflow Gate

**Refiner Status**: READY FOR PO APPROVAL

- **Priority**: P1 | **Sponsor**: QA & Accessibility Lead | **Status**: Ready | **Base Branch**: `epic/AB-1054-raci`
- **Scope**: `src/client` (`e2e/ab-1054d-walkthrough.spec.ts`, `raci.scss`)

## Behavioral Gherkin Scenarios

  Feature: RACI Full-Stack Walkthrough and Mobile Responsive Verification

    Scenario Outline: Unified walkthrough proves 3-persona RACI workflow, live audit findings, 403/500 error handling, and 375x812 mobile reflow
      Given the live .NET API and SQL Server database are running
      And the active persona is "<Persona>"
      When "ab-1054d-walkthrough.spec.ts" executes
      Then every step displays readable top: 12px captions (2500ms holds)
      And the interface switches to 375x812 mobile viewport with zero horizontal overflow
      And the page passes @axe-core/playwright with zero WCAG 2.2 AA violations
      And the UI displays localized content for "<Locale>"
      And the persona "<Persona>" has "<Permission>" access

      Examples:
        | Persona            | Locale | Permission      |
        | BidViewer          | en-GB  | Estimates.Read  |
        | DeliveryManager    | cy-GB  | Estimates.Write |
        | CommercialDirector | gd-GB  | Raci.Write      |

    Scenario: Invalid/Forbidden access state
      Given the active persona is "BidViewer"
      When they request POST "/api/raci/matrix"
      Then the response returns HTTP 403 with ProblemDetails "Forbidden"
      And the UI displays a clear "You do not have permission to perform this action" notification banner

    Scenario: Responsive reflow check
      Given the viewport is set to 375x812
      When the user navigates to "/builder"
      Then the workstreams are collapsed into a single-column stacked layout
      And horizontal scroll is disabled (scrollWidth <= innerWidth)


## Approved Design & Mockup Reference
- **Global Design System:** specs/design/DESIGN-SYSTEM.md (_design-tokens.scss + components.css)
- **Approved UI Mockup:** specs/mockups/wave2-raci-auditor.html (**Concept 2**: Compact RACI Ledger + Single Top Assignment Bar + Multi-Role R/C/I Chips + Single A + Dynamic /api/roles + Live AI Governance Auditor; NO bulk-fill Accountable; see specs/mockups/MOCKUP-DECISIONS.md)

