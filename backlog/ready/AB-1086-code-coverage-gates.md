# AB#1086 — Unified Code Coverage & Minimum Threshold Gates (.NET Coverlet & Angular Coverage)
- **Priority**: P2 | **Sponsor**: Principal Architect & QA Lead | **Status**: Ready
- **Scope**: `Directory.Build.props`, `tests/Pricing.Tests`, `src/client`, `AGENTS.md`

## Behavioral Gherkin Scenarios

    Feature: Automated Code Coverage Collection and Minimum Threshold Enforcement

      Scenario: .NET test suite collects Cobertura coverage and enforces Domain/Application thresholds
        Given Coverlet MSBuild and ReportGenerator are configured for the solution
        When "dotnet test /p:CollectCoverage=true /p:Threshold=80 /p:ThresholdType=line" executes
        Then line coverage meets or exceeds 80% overall (and >= 95% on Pricing.Domain)
        And a Markdown coverage summary table is generated for inclusion in REVIEW_PACK.md

      Scenario: Angular test suite produces V8 coverage summary for services and components
        Given code coverage is enabled in src/client/angular.json
        When "npm test -- --watch=false --code-coverage" executes
        Then coverage-summary.json is generated with line and branch metrics
        And AGENTS.md is updated so Section 4 of every REVIEW_PACK.md reports .NET and Angular coverage %
