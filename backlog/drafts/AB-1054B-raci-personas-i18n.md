# AB#1054B — RACI 3-Persona RBAC & Trilingual Localization (UI-15)
**Refiner Status**: READY FOR PO APPROVAL
- **Priority**: P1 | **Sponsor**: Assurance Lead | **Status**: Ready | **Base Branch**: `epic/AB-1054-raci`
- **Scope**: `src/Pricing.Api/Controllers/EstimatesController.cs`, `src/client` (`raci.html`, `raci.ts`, `raci.scss`, `i18n.ts`)

## Requirements & Technical Contract
- **Granular RBAC**: Implement `Raci.Read` and `Raci.Write` permission enforcement. 
  - `BidViewer`: `Raci.Read` only (403 on Write)
  - `DeliveryManager`: `Raci.Read`, `Raci.Write`
  - `CommercialDirector`: `Raci.Read`, `Raci.Write`
- **Localization**: Full support for `en-GB`, `cy-GB`, `gd-GB` for all UI labels, headings, and error/notification banners.
- **Mobile Reflow**: `375x812` stack layout, zero horizontal overflow (`scrollWidth <= innerWidth`).
- **Gherkin**: 3-outcome scenarios (`Valid`, `Empty/Warning`, `400/403/409`).

## Behavioral Gherkin Scenarios

    Feature: RACI 3-Persona Access Control and Trilingual Localization

      Scenario Outline: Role-Aware RACI Matrix Access Control (Raci.Read & Raci.Write)
        Given a saved estimate "<EstimateId>" exists
        And the active persona is "<Persona>"
        When they request GET "/api/estimates/<EstimateId>/raci"
        Then the UI renders with control state "<ControlState>"
        And direct PUT "/api/estimates/<EstimateId>/raci" returns HTTP <ExpectedStatus>

        Examples:
          | Persona            | EstimateId | ControlState | ExpectedStatus |
          | BidViewer          | EST-001    | read-only    | 403            |
          | DeliveryManager    | EST-001    | editable     | 200            |
          | CommercialDirector | EST-001    | editable     | 200            |

      Scenario Outline: 3-Outcome Gherkin for RACI Operations
        Given the active persona is "DeliveryManager"
        When they perform PUT "/api/estimates/{id}/raci" with "<Scenario>"
        Then the API returns HTTP <ExpectedStatus>
        And the UI displays "<UserMessage>"

        Examples:
          | Scenario       | ExpectedStatus | UserMessage |
          | Valid update   | 200            | Success     |
          | Empty payload  | 400            | Bad Request |
          | Unauthorized   | 403            | Forbidden   |
          | Conflict state | 409            | Conflict    |

      Scenario Outline: Localization of RACI Matrix UI Elements
        Given the active persona is "DeliveryManager"
        When viewing "/raci" in "<Locale>"
        Then the UI displays "<HeadingText>" in the localized language

        Examples:
          | Locale | HeadingText        |
          | en-GB  | RACI Matrix        |
          | cy-GB  | Matrics RACI       |
          | gd-GB  | Matrics RACI       |

      Scenario: Mobile Responsive Reflow (UI-05)
        Given the view is set to 375x812 mobile dimensions
        When viewing "/raci"
        Then the RACI matrix collapses into a single-column stacked layout
        And no horizontal overflow is detected (scrollWidth <= innerWidth)

## Approved Design & Mockup Reference
- **Global Design System:** specs/design/DESIGN-SYSTEM.md
- **Approved UI Mockup:** specs/mockups/wave2-raci-auditor.html

