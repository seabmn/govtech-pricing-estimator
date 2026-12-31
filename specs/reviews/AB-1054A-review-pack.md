# AB-1054A Review Pack: Core RACI Matrix Persistence

## Gherkin Features & Scenarios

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

## Git Diff (Stats vs Master)
47 files changed, 1088 insertions(+), 1455 deletions(-)

## Standards Audit
- Angular components follow standalone/standalone imports convention.
- E2E tests use `runDualViewportWalkthrough` helper as required.
- RACI matrix persistence logic is implemented in `RaciComponent` and calls the `PUT` API endpoint as specified in the technical contract.

## Change & Deletion Rationale
- `RaciComponent` created to implement the UI for the RACI matrix.
- `app.routes.ts` updated to include the `/raci` route.
- `NotificationComponent` updated to allow identifying the banner for E2E tests.

## Walkthrough
[Watch AB-1054A Walkthrough Video](videos/ab-1054a.webm)

## Human Sign-Off
- [ ] Human Sign-Off
