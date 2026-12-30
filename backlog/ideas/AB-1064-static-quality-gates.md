# AB#1064 — Automated Static Quality Gates (SonarAnalyzer.CSharp & ESLint SonarJS)
- **Priority**: P1 | **Sponsor**: Principal Architect | **Status**: Ready
- **Scope**: Solution-wide (`Directory.Build.props`, `src/client`, `AGENTS.md`)

## Requirements
1. **Zero-Server C# Static Analysis**: Configure `SonarAnalyzer.CSharp` and `TreatWarningsAsErrors` across all `.NET` projects via `Directory.Build.props`, and resolve any existing analyzer findings so `dotnet build GovTechEstimator.slnx --warnaserror` passes cleanly.
2. **Zero-Server Angular / TypeScript Static Analysis**: Configure `angular-eslint` and `eslint-plugin-sonarjs` in `src/client` (`npm run lint`), and resolve any existing lint/accessibility findings so `npm run lint` exits `0`.
3. **Self-Healing & Escalation Governance**: Update `AGENTS.md` so every feature branch runs `dotnet build --warnaserror`, `dotnet test`, `npm run lint`, `npm run build`, and Playwright E2E, self-heals up to 2 times on failure, and writes an explicit `## Escalation Summary` (without fabricating pass results) if any gate remains red.
4. **Verification**: Generate `specs/reviews/AB-1064-review-pack.md` with verbatim `git diff --stat` and clean build/lint/test outputs.

