# Review Pack: AB#1064 — Automated Static Quality Gates (SonarAnalyzer.CSharp & ESLint SonarJS)

## 1. Specification Delta
- **Summary**: Implemented zero-server automated static quality gates across the .NET solution (`Directory.Build.props` with `SonarAnalyzer.CSharp` and `TreatWarningsAsErrors`) and the Angular client (`angular-eslint` and `eslint-plugin-sonarjs`, `npm run lint`), resolved all analyzer and linter findings, updated self-healing escalation governance in `AGENTS.md`, and captured visual before/after artifacts.
- **git diff specs/**:
```markdown
specs/changes/AB-1064-static-quality-gates.md (new file)
```

## 2. Architectural & Blast-Radius Impact
- **git diff --stat master**:
```text
 .opencode/standards/angular-ui.md                  |    2 -
 .../AB-1067-duplicate-banner-and-title-label.md    |   10 -
 src/Pricing.Api/Controllers/EstimatesController.cs |   31 +-
 src/Pricing.Api/Program.cs                         |    2 +-
 src/Pricing.Application/EstimateService.cs         |   15 +-
 .../SqlEstimateRepository.cs                       |   13 +-
 src/client/package-lock.json                       | 1706 +++++++++++++++++++-
 src/client/package.json                            |    7 +-
 .../src/app/builder/role-palette/role-palette.html |    4 +-
 src/client/src/app/pricing-state.service.ts        |   96 +-
 tests/Pricing.Tests/EstimateServiceTests.cs        |    2 +-
 11 files changed, 1790 insertions(+), 98 deletions(-)
```
- **Untouched Projects**: `Pricing.Domain` (zero external dependencies and pure domain logic preserved).

## 3. Per-Project Breakdown
- **Root / Global (`Directory.Build.props`)**: Added root MSBuild properties for `SonarAnalyzer.CSharp` enforcement and `TreatWarningsAsErrors` across all .NET projects.
- **`Pricing.Application` & `Pricing.Infrastructure` & `Pricing.Api` & `Pricing.Tests`**: Refactored code to resolve Sonar analyzer findings (e.g. S3358 nested ternaries, S6966 RunAsync, S6932 model binding, S2325 static helpers).
- **`src/client`**: Configured `angular-eslint` and `eslint-plugin-sonarjs`, added `npm run lint`, updated `role-palette.html` for accessibility (button role), and fully typed `PricingStateService` avoiding `any`.

## 4. Standards Compliance Audit
- **NET-01 (Financial Precision)**: [PASS]
- **NET-02 (Clean Architecture Boundaries)**: [PASS]
- **NET-03 (C# Conventions)**: [PASS]
- **NET-04 (Persistence & Security)**: [PASS]
- **NET-05 (Verification Gate)**: [PASS] (`dotnet build GovTechEstimator.slnx --warnaserror` passed with 0 warnings, 0 errors; `dotnet test` passed 17/17 tests).
- **ANG-01 (Modern Angular & Strict Typing)**: [PASS]
- **ANG-02 (Reactive Accuracy)**: [PASS]
- **ANG-03 (Component Granularity)**: [PASS]
- **UI-01..04 (GOV.UK & Accessibility)**: [PASS]
- **UI-05 (Automated Accessibility & E2E Gate)**: [PASS] (`npm run lint` exited 0; `npm run build` passed; `npm run test:e2e` passed 17/17 tests).
- **SEC-01..05 (Security Baseline)**: [PASS]

## 5. Visual Before & After
![Before](assets/AB-1064-before.png)
![After](assets/AB-1064-after.png)

## 6. Live Verification & Human Sign-Off Checklist
### Local Test Instructions
1. Run backend build and unit tests:
   ```powershell
   dotnet build GovTechEstimator.slnx --warnaserror
   dotnet test tests/Pricing.Tests/Pricing.Tests.csproj
   ```
2. Run client lint, build, and E2E tests:
   ```powershell
   cd src/client
   npm run lint
   npm run build
   npm run test:e2e
   ```

### Human Sign-Off Reviewer Checklist
- [ ] Review C# static analysis configuration in `Directory.Build.props` and sonar rule resolutions.
- [ ] Review ESLint / SonarJS configuration and lint/accessibility fixes in `src/client`.
- [ ] Verify `dotnet build --warnaserror`, `dotnet test`, `npm run lint`, `npm run build`, and Playwright E2E pass 100%.
- [ ] Confirm absence of regressions in GDS UI chrome and Estimate Builder interactions.
