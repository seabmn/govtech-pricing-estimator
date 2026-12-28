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
## Unified Reporting Script (`scripts/get-coverage-report.ps1`)
- Create `scripts/get-coverage-report.ps1` that executes both `.NET` Coverlet collection and Angular V8 coverage, parses `coverage.cobertura.xml` and `src/client/coverage/coverage-summary.json`, and outputs one unified Markdown coverage table (`.NET Domain`, `.NET Overall`, `Angular`, and `Combined Weighted Coverage`) ready to embed in `specs/reviews/AB-XXXX-review-pack.md` and publish in Azure DevOps / GitHub Actions.

## Advanced Assurance Upgrades (Playwright V8, Diff-Ratchet & Stryker Mutation Testing)
1. **Playwright E2E Coverage Merging**: Instrument Playwright E2E runs (`v8-to-istanbul` / `istanbul-lib-coverage`) so browser journeys merge into `src/client/coverage/coverage-summary.json` alongside Angular unit tests.
2. **Diff-Coverage Ratchet (Clean as You Code)**: Update `scripts/get-coverage-report.ps1` to calculate line coverage specifically on changed lines (`git diff master`), failing if new/modified lines fall below `85%`.
3. **Mutation Testing Gate (`Stryker.NET`)**: Configure `stryker-config.json` targeting `Pricing.Domain` so `dotnet stryker` verifies mutation score >= `85%` on financial and domain invariants.

## Same-Language Coverage Merging Architecture (No Cross-Language Distortion)
- **Backend C# Pillar (`ReportGenerator` Merge)**: Merge `dotnet test` Cobertura XML (xUnit + `WebApplicationFactory`) with optional `dotnet-coverage` Cobertura XML from full-stack API runs into one unified C# coverage report.
- **Frontend TypeScript Pillar (`nyc merge`)**: Merge Angular unit-test Istanbul JSON with Playwright V8-to-Istanbul JSON into one unified TypeScript coverage report so UI code tested via Playwright is never misreported as untested.
- **Side-by-Side Reporting**: Display Backend C# and Frontend TypeScript coverage as distinct rows in `REVIEW_PACK.md` rather than averaging across different languages.

## Clickable HTML Coverage Reports & Azure DevOps Integration
- **Local Clickable HTML Bundle**: Configure `ReportGenerator` (`-reporttypes:HtmlInline_AzurePipelines;MarkdownSummaryGithub;Cobertura`) so running `scripts/get-coverage-report.ps1` outputs a clickable line-by-line red/green HTML report at `artifacts/coverage-report/index.html` (gitignored) showing whether every C# and TypeScript line was hit at least once across unit, HTTP integration, and Playwright E2E tests.
- **Azure DevOps Pipeline Support**: Add/update `azure-pipelines.yml` (or CI workflow) to run `scripts/get-coverage-report.ps1` and publish merged Cobertura/HTML results via `PublishCodeCoverageResults@2` for interactive PR diff-coverage inspection in ADO.

## First-Pass Verification Artifacts (AB-1086)
- **E2E Spec**: `src/client/e2e/ab-1086-walkthrough.spec.ts` (run via `npx playwright test e2e/ab-1086-walkthrough.spec.ts` only; include `data-testid="e2e-caption"` step overlays with 800ms holds).
- **Screenshots**: `specs/reviews/assets/AB-1086-before.png` and `specs/reviews/assets/AB-1086-after.png`.
- **Video**: `specs/reviews/videos/ab-1086.webm` (single self-contained walkthrough video for AB-1086 only).
- **Review Pack**: `specs/reviews/AB-1086-review-pack.md` containing `git diff --stat master`, 3-Outcome test proof, and working relative links to all 3 media artifacts.
