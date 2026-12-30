# AB#1054B — RACI 3-Persona RBAC & Trilingual Localization (UI-15)
**Refiner Status**: READY FOR PO APPROVAL
- **Priority**: P1 | **Sponsor**: Assurance Lead | **Status**: Ready | **Base Branch**: `epic/AB-1054-raci`
- **Scope**: `src/Pricing.Api/Controllers/EstimatesController.cs`, `src/client` (`raci.html`, `raci.ts`, `raci.scss`, `i18n.ts`)

## Requirements & Technical Contract
- **Granular RBAC**: Implement `Raci.Write` permission enforcement. `BidViewer` (Read-only), `DeliveryManager` (Write), `CommercialDirector` (Write).
- **Localization**: Ensure `en-GB`, `cy-GB`, and `gd-GB` support for all UI elements.
- **Mobile Reflow**: Ensure `375x812` mobile view renders correctly.

## Behavioral Gherkin Scenarios

    Feature: RACI 3-Persona Access Control and Trilingual Localization

      Scenario Outline: Role-Aware RACI Matrix Access Control (Raci.Write)
        Given a saved estimate exists
        And the active persona is "<Persona>" (Raci.Write = <HasWriteAccess>)
        When they request GET "/api/estimates/{id}/raci"
        Then the UI renders with control state "<ControlState>"
        And direct PUT "/api/estimates/{id}/raci" returns HTTP <ExpectedStatus>

        Examples:
          | Persona            | HasWriteAccess | ControlState | ExpectedStatus |
          | BidViewer          | false          | read-only    | 403            |
          | DeliveryManager    | true           | editable     | 200            |
          | CommercialDirector | true           | editable     | 200            |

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
