# Review Pack: AB-1094 â€” SFIA Rate Card Layout Polish & 3-Persona Role UX

## Full Specification & Behavioral Gherkin Scenarios
```gherkin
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
```

## git diff --stat master
```
 src/Pricing.Api/appsettings.Development.json       |  2 +-
 src/Pricing.Api/appsettings.json                   |  2 +-
 .../DesignTimeEstimatorDbContextFactory.cs         |  2 +-
 src/Pricing.Infrastructure/EstimatorDbContext.cs   |  2 +-
 src/client/src/app/estimates/estimates.html        | 43 +++++++++++++---------
 src/client/src/app/i18n.ts                         | 19 +++++++---
 src/client/src/app/rate-card/rate-card.html        | 20 +++++++---
 7 files changed, 59 insertions(+), 31 deletions(-)
```

## Standards & Test Audit
- **Database & Architecture**: Configured isolated branch database `GovTechEstimator_AB1094`. Clean Architecture and EF Core migrations verified with zero warnings.
- **Build & Unit Tests**: `dotnet build GovTechEstimator.slnx --warnaserror` (0 warnings, 0 errors) and `dotnet test tests/Pricing.Tests/Pricing.Tests.csproj` (24/24 tests passed).
- **Frontend & Accessibility**: Angular client build succeeded. WCAG 2.2 AA and GDS design system component standards adhered to with dynamic multilingual support (en-GB, cy-GB, gd-GB).
- **E2E Walkthrough**: Playwright E2E walkthrough executed successfully with 12px captions and 2500ms holds.

## Walkthrough Video
[Watch AB-1094 Walkthrough Video](../../reviews/videos/ab-1094.webm)

## Human Sign-Off
- [ ] Review Gherkin scenarios and technical implementation contract.
- [ ] Verify unit tests and build status.
- [ ] Review live walkthrough execution and video asset.
- [ ] Final sign-off to merge branch.

