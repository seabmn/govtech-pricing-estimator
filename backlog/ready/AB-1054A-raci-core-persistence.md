# AB#1054A — Core RACI Matrix Persistence, SortOrder & Estimate Selector
**Refiner Status**: READY FOR PO APPROVAL
- **Priority**: P1 | **Sponsor**: Assurance Lead | **Status**: Ready | **Base Branch**: `epic/AB-1054-raci`
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client` (`src/app/raci/`), `tests/Pricing.Tests`

## Technical Contract & RBAC
- **Resource**: `RaciMatrix`
- **Permissions**: `Raci.Read`, `Raci.Write`
- **Endpoints**: `GET /api/estimates/{id}/raci`, `PUT /api/estimates/{id}/raci`
- **DataModel**: `RaciEntity` (EstimateId, DeliverableId, RoleId, SortOrder)
- **RBAC Matrix**:
  | Persona            | Raci.Read | Raci.Write |
  |--------------------|-----------|------------|
  | BidViewer          | true      | false      |
  | DeliveryManager    | true      | true       |
  | CommercialDirector | true      | true       |

## Behavioral Gherkin Scenarios

    Feature: Core RACI Matrix Persistence

      Scenario Outline: Successful RACI Matrix Persistence
        Given a saved estimate exists with ID "<EstimateId>"
        And the active persona is "<Persona>" (Raci.Write = <CanWrite>)
        When the user opens "/raci", assigns SFIA roles to all 5 GDS deliverables, reorders rows, and clicks "Save RACI Matrix"
        Then the RACI matrix persists in SQL Server with exact SortOrder "<Order>"
        And a green GOV.UK success banner appears localized in "<Locale>"

        Examples:
          | Persona            | CanWrite | EstimateId | Order     | Locale |
          | CommercialDirector | true     | E-001      | 1,2,3,4,5 | en-GB  |
          | DeliveryManager    | true     | E-001      | 5,4,3,2,1 | cy-GB  |
          | CommercialDirector | true     | E-001      | 3,1,4,2,5 | gd-GB  |

      Scenario Outline: RACI Matrix 400/403/409 Handling
        Given a saved estimate exists with ID "<EstimateId>"
        And the active persona is "<Persona>"
        When the user submits invalid RACI data (missing roles)
        Then the API returns HTTP 400 Bad Request with RFC 7807 ProblemDetails
        And the UI displays an error banner: "<ErrorMessage>"
        
        Examples:
          | Persona            | EstimateId | ErrorMessage |
          | DeliveryManager    | E-001      | Missing required role assignments |

      Scenario: Unauthorized RACI Persistence Forbidden (403)
        Given a saved estimate exists with ID "E-001"
        And the active persona is "BidViewer" (Raci.Write = false)
        When the user attempts PUT "/api/estimates/E-001/raci"
        Then the API returns HTTP 403 Forbidden with RFC 7807 ProblemDetails
        And the UI displays a clear red GOV.UK warning banner: "You do not have permission to modify this RACI matrix."

      Scenario: RACI Conflict Persistence (409)
        Given a saved estimate exists with ID "E-001"
        And the estimate has been updated in another session
        When the user attempts PUT "/api/estimates/E-001/raci"
        Then the API returns HTTP 409 Conflict with RFC 7807 ProblemDetails
        And the UI displays a warning banner: "Estimate RACI matrix has been modified elsewhere. Please refresh."

      Scenario Outline: Empty/Warning State
        Given a new estimate with no saved RACI rows
        When opened in "/raci" in locale "<Locale>"
        Then all 5 mandatory GDS deliverables appear
        And all 4 RACI role chip groups (R, A, C, I) default to unassigned with the Single Top Assignment Bar ready (localized)
        And a warning banner is displayed: "RACI matrix unassigned"
        
        Examples:
          | Locale |
          | en-GB  |
          | cy-GB  |
          | gd-GB  |

## Mobile Responsive Layout (`375x812`)
- **Responsive Reflow**: Collapse RACI matrix columns into a stacked card layout for each deliverable on viewport widths `< 768px`.
- **Touch-Friendly Assignment**: Use accessible dropdowns (localized) for RACI roles on mobile, ensuring no pointer-based drag-and-drop is required.
- **Accessibility**: Zero `@axe-core/playwright` violations on `375x812` viewport.

## Approved Design & Mockup Reference
- **Global Design System:** specs/design/DESIGN-SYSTEM.md (_design-tokens.scss + components.css)
- **Approved UI Mockup:** specs/mockups/wave2-raci-auditor.html (**Concept 2**: Compact RACI Ledger + Single Top Assignment Bar + Multi-Role R/C/I Chips + Single A + Dynamic /api/roles + Live AI Governance Auditor; NO bulk-fill Accountable; see specs/mockups/MOCKUP-DECISIONS.md)


