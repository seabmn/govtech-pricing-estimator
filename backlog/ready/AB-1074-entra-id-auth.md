# AB#1074 — Microsoft Entra ID Production Auth & Development Persona Toggle
- **Priority**: P1 | **Sponsor**: Principal Architect & Security Lead | **Status**: Ready
- **Scope**: `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`

## Behavioral Gherkin Scenarios

    Feature: Entra ID Production Authentication and Dev Persona Switcher

      Scenario: Development environment allows X-Active-Persona header override
        Given ASPNETCORE_ENVIRONMENT is "Development"
        When a request includes header "X-Active-Persona: CommercialDirector"
        Then CurrentUserContext resolves persona "CommercialDirector" with CanEditRateCard true

      Scenario: Production environment ignores X-Active-Persona header and reads Entra ID role claims
        Given ASPNETCORE_ENVIRONMENT is "Production"
        When an unauthenticated request sends "X-Active-Persona: CommercialDirector" without a valid bearer token
        Then the API rejects the request with HTTP 401 Unauthorized

