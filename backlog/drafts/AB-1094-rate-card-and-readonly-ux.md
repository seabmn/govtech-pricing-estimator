# AB#1094 — SFIA Rate Card Layout Polish & 3-Persona Role UX (UI-15)

**Refiner Status**: READY FOR PO APPROVAL

- **Priority**: P1 | **Sponsor**: Commercial Director
- **Scope**: `src/client` (`rate-card.html`, `builder.html`, `estimates.html`), `src/Pricing.Api` (Permissions), `src/client/e2e/ab-1094-walkthrough.spec.ts`

## Requirements & Technical Contract
- Implement granular Resource-Action permissions:
  - `RateCards.View` (All personas)
  - `RateCards.Edit` (CommercialDirector only)
  - `Estimates.Write` (DeliveryManager, CommercialDirector)
  - `Estimates.Delete` (CommercialDirector only)
- Align all UI components with GDS Design System (WCAG 2.2 AA).
- Maintain 375x812 mobile responsive layout with zero horizontal overflow.
- Ensure all localized strings (en-GB, cy-GB, gd-GB) are dynamic.

## Behavioral Gherkin Scenarios

    Feature: SFIA Rate Card Polish and Granular 3-Persona Role UX

      Scenario Outline: Rate card displays correct controls based on RateCards.Edit permission
        Given the active persona is "<Persona>" (RateCards.Edit = <HasEdit>)
        When the user opens "/rate-card" in "en-GB"
        Then the table headers display localized "Role" and "Daily Rate"
        And all 7 seeded SQL SFIA roles render with accurate day rates
        And the "Publish New Version" button visibility is <ButtonVisibility>

        Examples:
          | Persona            | HasEdit | ButtonVisibility |
          | BidViewer          | false   | hidden           |
          | DeliveryManager    | false   | hidden           |
          | CommercialDirector | true    | visible          |

      Scenario Outline: Estimate register action visibility based on RBAC
        Given the active persona is "<Persona>" (Estimates.Write = <HasWrite>, Estimates.Delete = <HasDelete>)
        When the user visits "/estimates"
        Then the "Save Estimate" button is <SaveVisibility>
        And the "Delete" button is <DeleteVisibility>

        Examples:
          | Persona            | HasWrite | HasDelete | SaveVisibility | DeleteVisibility |
          | BidViewer          | false    | false     | hidden         | hidden           |
          | DeliveryManager    | true     | false     | visible        | hidden           |
          | CommercialDirector | true     | true      | visible        | visible          |

      Scenario: Rate card displays warning when no SFIA roles are defined
        Given the database contains zero `RoleRateEntity` records
        When the user opens "/rate-card"
        Then a GDS warning banner "No SFIA roles currently defined" is shown
        And the table body is empty

      Scenario Outline: Unauthorized attempts to delete estimates return 403 Forbidden
        Given the active persona is "<Persona>"
        When they request DELETE "/api/estimates/{id}"
        Then the response returns HTTP <StatusCode>
        And the response includes a ProblemDetails error indicating "403 Forbidden"

        Examples:
          | Persona            | StatusCode |
          | BidViewer          | 403        |
          | DeliveryManager    | 403        |
          | CommercialDirector | 204        |


