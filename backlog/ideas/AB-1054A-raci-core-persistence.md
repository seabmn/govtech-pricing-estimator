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

      Scenario: Empty RACI Matrix Initialization
        Given a new estimate with no saved RACI rows
        When opened in "/raci" in locale "en-GB"
        Then all 5 mandatory GDS deliverables appear
        And all 4 RACI role columns (R, A, C, I) default to "-- Select Role --" (localized)

      Scenario: Unauthorized RACI Persistence Forbidden
        Given a saved estimate exists with ID "E-001"
        And the active persona is "BidViewer" (Raci.Write = false)
        When the user attempts PUT "/api/estimates/E-001/raci"
        Then the API returns HTTP 403 Forbidden with RFC 7807 ProblemDetails
        And the UI displays a clear red GOV.UK warning banner: "You do not have permission to modify this RACI matrix."

## Approved Design & Mockup Reference
- **Global Design System:** specs/design/DESIGN-SYSTEM.md (_design-tokens.scss + components.css)
- **Approved UI Mockup:** specs/mockups/wave2-raci-auditor.html (**Concept 2**: Compact RACI Ledger + Single Top Assignment Bar + Multi-Role R/C/I Chips + Single A + Dynamic /api/roles + Live AI Governance Auditor; NO bulk-fill Accountable; see specs/mockups/MOCKUP-DECISIONS.md)

