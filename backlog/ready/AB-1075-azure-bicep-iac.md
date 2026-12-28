# AB#1075 — Azure Bicep Infrastructure-as-Code & Single-Origin Hosting
- **Priority**: P2 | **Sponsor**: Platform Engineering | **Status**: Ready
- **Scope**: `infra/main.bicep`, `src/Pricing.Api/Program.cs`, `tests/Pricing.Tests`

## Behavioral Gherkin Scenarios

    Feature: Azure Bicep IaC and Single-Origin Production Hosting

      Scenario: Bicep template provisions App Service, Azure SQL with Managed Identity, and App Insights
        Given the deployment template "infra/main.bicep"
        When validated with "az bicep build --file infra/main.bicep"
        Then it compiles cleanly with zero errors and uses Managed Identity (no hardcoded SQL passwords)

      Scenario: Pricing.Api serves Angular SPA fallback routes when static web root exists
        Given compiled Angular assets exist in wwwroot
        When a browser requests "/builder" or "/estimates"
        Then Pricing.Api serves index.html with HTTP 200 OK

## First-Pass Verification Artifacts (AB-1075)
- **E2E Spec**: `src/client/e2e/ab-1075-walkthrough.spec.ts` (run via `npx playwright test e2e/ab-1075-walkthrough.spec.ts` only; include `data-testid="e2e-caption"` step overlays with 800ms holds).
- **Screenshots**: `specs/reviews/assets/AB-1075-before.png` and `specs/reviews/assets/AB-1075-after.png`.
- **Video**: `specs/reviews/videos/ab-1075.webm` (single self-contained walkthrough video for AB-1075 only).
- **Review Pack**: `specs/reviews/AB-1075-review-pack.md` containing `git diff --stat master`, 3-Outcome test proof, and working relative links to all 3 media artifacts.
