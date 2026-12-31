# Autonomous Agentic Engineering Playbook — GovTech Pricing Estimator

This playbook captures the empirical engineering lessons, governance guardrails, and operational patterns proven while building the **GovTech Pricing Estimator** (`.NET 10`, `SQL Server 2025`, `Angular`, `govuk-frontend`).

## 1. Core Operating Model (Human Product Owner + Autonomous Agents)
- **Role Separation**: The human acts strictly as **Product Owner & Principal Architect** (writing Gherkin-backed backlog stories, reviewing `REVIEW_PACK.md` visual dossiers, and controlling merges to `master`). Agents own 100% of implementation, test authoring, analyzer remediation, and verification.
- **Git Worktree & Database Isolation**: Every story executes in an isolated worktree (`E:\dev\worktrees\AB-XXXX`) with its own ephemeral SQL Server database (`GovTechEstimator_ABXXXX`) and port (`505X`), never touching `master` until human sign-off.
- **Housekeeping Scripts**:
  - `scripts/reset-dev-db.ps1`: Rebuilds the local `Development` database cleanly from `master` migrations.
  - `scripts/cleanup-merged.ps1`: Drops orphan `GovTechEstimator_AB*` databases once their worktrees are merged/removed.

## 2. LLM Quota & Execution Physics (Google AI Studio Free Tier)
- **Sequential Over Parallel**: Launching 7 concurrent workers collides immediately on per-minute token (`TPM`) and request (`RPM`) limits. Running **1 story sequentially** with a 30-second cooldown and automatic failover between **`gemini-3.5-flash-lite`** and **`gemini-3.1-flash-lite`** (~2,000 combined RPD) yields 4–6 complete full-stack stories per day at £0.00.
- **Model Routing by Quota Envelope**: Reserve low-RPD reasoning models (`gemini-3-flash-preview`, `20 RPD`) strictly for targeted single-pass audits—never multi-turn builder loops.
- **Deterministic Verification Before Marking Ready**: Batch runners must verify `Test-Path specs/reviews/AB-XXXX-review-pack.md` on disk before marking a branch `READY FOR REVIEW`.

## 3. Automated Quality, Architecture & Data-Safety Guardrails
- **Zero-Server Static Analysis (`AB#1064`)**: `SonarAnalyzer.CSharp` (`TreatWarningsAsErrors` in `Directory.Build.props`) + `angular-eslint` & `eslint-plugin-sonarjs` (`npm run lint`) enforce complexity, security, and accessibility rules on every build.
- **Clean Architecture & Drift Gates (`AB#1068`)**: `NetArchTest.Rules` (`ArchitectureTests.cs`) blocks EF Core in `Pricing.Api`, enforces domain boundaries, and asserts `!db.Database.HasPendingModelChanges()`.
- **Production Data-Safety Migration Gates (`AB#1069`)**: `MigrationSafetyTests.cs` fails the build if any new migration calls `DropTable`, `DropColumn`, `TRUNCATE`, or `DELETE FROM` without `[AllowDestructiveMigration]`, bans `EnsureDeleted()` in production code, and gates `MigrateAsync()` behind `Database:AutoMigrateOnStartup`.
- **CI/CD Database Portability (`AB#1085`)**: Tests use real SQL Server 2025 locally and relational SQLite in-memory (`DataSource=:memory:`) on GitHub Actions / Azure DevOps agents without SQL Server.

## 4. Preventing Agent Thrashing & Context Bloat
- **Hypothesis-Driven Debugging (`AGENTS.md`)**: On any test failure, agents must capture console/network/DOM telemetry (`error-context.md`), rank 3–4 falsifiable hypotheses, and empirically isolate the root cause before editing code.
- **Feature-Scoped E2E & Selective Video Walkthroughs (`ANG-07` & `UI-14`)**: Each story creates its own `e2e/ab-XXXX-<feature>.spec.ts` file (preventing linear monolith bloat in `estimator.spec.ts`), recording short per-scenario `.webm` walkthrough videos (`video: 'on'`) for new features and `retain-on-failure` videos/traces for regression tests at zero API token cost.
- **Evidence-Backed Review Packs**: Every `specs/reviews/AB-XXXX-review-pack.md` embeds real Before/After screenshots, per-scenario `.webm` video links, clickable HTML coverage links (`artifacts/coverage-report/index.html`), verbatim `git diff --stat master`, and unchecked `- [ ]` human sign-off checklists.

## 5. Unified State-Driven Orchestrator & Feature Mockup Graveyard
- **Single Orchestrator (scripts/run-daemon.ps1):** Routes status: "idea" through spec-refiner <-> spec-critic (gemini-3.1-flash-lite) into acklog/drafts/ (status: "draft"), pauses for human Product Owner promotion (promote-spec.ps1), and routes status: "pending" through uilder -> Test-WorktreeGates -> eview-gate (with 2.5s extracted PNG frames and 375x812 mobile reflow checks) -> auto-merge to epic/*.
- **Design System & Mockup Graveyard (specs/design/DESIGN-BRIEF.md & specs/mockups/MOCKUP-DECISIONS.md):** Before coding UI features, human PO + assistant lock interactive Desktop/Mobile HTML mockups and explicitly document rejected concepts/anti-patterns so lightweight LLMs translate approved layouts 1:1 without layout thrashing.

