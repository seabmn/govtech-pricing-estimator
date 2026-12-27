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
