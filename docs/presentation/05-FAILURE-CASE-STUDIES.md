# 05 — Engineering Failure Case Studies & Guardrail Remediation

This document records six real failure modes encountered during autonomous multi-agent development—along with the root-cause analysis and deterministic guardrails built to prevent recurrence.

## Case Study 1: Blind Retry Thrashing vs. Hypothesis-Driven Debugging (`AB#1060`)
- **Incident**: When refactoring `window.alert()` into an inline GOV.UK notification banner, a Flash-Lite builder model failed the same Playwright visibility assertion 4 times in a row, making speculative edits and burning ~80 RPD without inspecting browser runtime state.
- **Root Cause**: Without an explicit diagnostic protocol, LLMs default to guessing code patches from stack traces rather than inspecting DOM snapshots (`error-context.md`), console logs, and network traffic.
- **Remediation**: Codified the **Hypothesis-Driven Debugging Protocol** in `AGENTS.md` alongside a **2-Strike Circuit Breaker**—requiring agents to capture console/network/DOM telemetry, rank 3–4 falsifiable hypotheses, and empirically isolate the defect before editing code.
- **Outcome**: Resolved the defect on the very next pass (`17/17` Playwright E2E tests green).

## Case Study 2: Token & Quota Economics (`RPD` vs. `TPM`) & Rework Prevention
- **Incident**: Launching 7 concurrent worktrees triggered immediate `429 TooManyRequests` (`TPM`) failures (`0/7` completed). Separately, assigning `gemini-3-flash-preview` to a multi-turn builder loop exhausted its `20 RPD` free-tier ceiling mid-investigation.
- **Root Cause**: Free-tier quotas enforce three simultaneous limits (`RPD`, `RPM`, `TPM`). Parallel reads blow through `TPM`, while low-RPD reasoning models cannot sustain 20-turn builder sessions.
- **Remediation**:
  1. Switched to a **sequential worker queue** with 30-second cooldowns and automatic `429` failover between `gemini-3.5-flash-lite` and `gemini-3.1-flash-lite` (~2,000 combined RPD).
  2. Reserved low-RPD models strictly for targeted single-pass audits.
  3. Skipped redundant LLM `@code-reviewer` passes on pure UI fixes covered by deterministic ESLint + Playwright + `axe-core` gates (`-40%` RPD burn per story).
  4. Moved rich technical rules out of ephemeral prompts into version-controlled `AGENTS.md` and Gherkin specs so agents succeed in fewer turns.

## Case Study 3: "Green Automated Tests, Broken User Experience" (`AB#1048`, `AB#1060`, `AB#1067`)
- **Incident**: Automated unit and `axe-core` accessibility suites passed 100%, yet human inspection of `REVIEW_PACK.md` screenshots exposed three real defects:
  1. Missing `govuk-frontend-supported` body class leaving GDS tabs/accordions unstyled (`AB#1048`).
  2. A standalone screenshot script capturing a `502 Bad Gateway` proxy error banner and labeling it `after.png` (`AB#1060`).
  3. An Estimate Title `<input>` using `aria-label` without a visible `<label>`—passing `axe-core` while failing GDS Service Standard visibility rules (`AB#1067`).
- **Remediation**: Required human visual review of Before/After PNGs before merging, added `ANG-06` (assert expected UI state before taking `after.png`), and added `UI-13` (mandating visible `<label class="govuk-label">` on every input).

## Case Study 4: Multi-Branch EF Core & Domain Schema Collisions (`AB#1051` + `AB#1052`)
- **Incident**: Merging `AB#1051` (Versioned Rate Cards) into `AB#1052` (Blended Cost & Margin) produced 21 compiler errors and `EstimatorDbContextModelSnapshot.cs` conflicts.
- **Root Cause**: Concurrent feature branches modified the same core entity (`RoleRateEntity` / `EstimateAllocation`) and database migration snapshot.
- **Remediation**: Grouped conflicting math/schema stories into sequential single-story batches (`backlog/BATCH-PLAN.md`), added the **EF Snapshot Conflict Rule** to `AGENTS.md`, and created `scripts/reset-dev-db.ps1` and `scripts/cleanup-merged.ps1` to isolate branch databases.

## Case Study 5: Live Production Data-Loss Risk in Agent-Generated Migrations (`AB#1069`)
- **Incident**: AI agents resolving EF Core model changes naturally generate `DropColumn`, `DropTable`, or `EnsureDeleted()`, which would destroy live customer data upon Azure deployment.
- **Remediation**: Added `MigrationSafetyTests.cs` (failing `dotnet test` if any post-baseline migration contains destructive DDL/DML without `[AllowDestructiveMigration]`) and gated startup `MigrateAsync()` behind `Database:AutoMigrateOnStartup`.

## Case Study 6: Hallucinated Review Evidence & Linear Test Suite Bloat (`ANG-07`, `UI-14`)
- **Incident**: Early review packs linked non-existent screenshots or wrote `(Pending run)` placeholders, while appending every new E2E test into one monolithic `estimator.spec.ts` caused linear token and runtime growth.
- **Remediation**: Added `Test-Path` artifact verification to the batch orchestrator, banned `(Pending run)` placeholders in `AGENTS.md`, and introduced `ANG-07` + `UI-14` so each story creates its own `e2e/ab-XXXX-<feature>.spec.ts` with per-scenario `.webm` walkthrough videos at zero token cost.

---

## Case Study 7: The `409 Conflict` Trap on Draft Estimates (`AB#1051` -> `AB#1088`)
- **Symptom**: Creating and saving a new estimate succeeded (`201 Created`), but adding a second role and clicking **Save Estimate** again—or clicking **Delete** on `/estimates`—failed with `HTTP 409 Conflict`.
- **Root Cause**: `AB#1051` seeded rate card `v1.0` with `IsLocked = true` (intended to freeze the *rate card's day rates*) and mistakenly blocked `UpdateEstimateAsync` and `DeleteEstimateAsync` whenever `rateCardVersion.IsLocked` was true. Mocked Playwright tests (`page.route`) returned fake `200 OK` responses and completely missed the bug.
- **Permanent Fix**: Banned happy-path API mocks in Playwright (`ANG-06` / `ANG-09`) and mandated real-database lifecycle tests (`Create -> Add Resource -> Re-Save -> Delete`) against the seeded `v1.0` rate card.

## Case Study 8: Silent "Dead Buttons" on Empty Audit Responses (`AB#1054` & `AB#1061`)
- **Symptom**: Clicking **Run RACI & AI Audit** (`AB#1054`) or **Audit** (`AB#1061`) sent valid HTTP requests (`200 OK`), yet nothing appeared on screen.
- **Root Cause**: Specs only described the happy path; components stored the API response in signals without rendering an output panel or an empty-state message (`govuk-inset-text`) when `[]` was returned.
- **Permanent Fix**: Added **3-Outcome Behavioral Coverage** (`Valid`, `Empty/Warning`, `Invalid`) to `AGENTS.md` and `ANG-10` to `.opencode/standards/angular-ui.md`.

## Case Study 9: Agent Self-Certification vs. Deterministic Exit-Code Gates (`AB#1052`)
- **Symptom**: An agent wrote `[BLOCKER] Tests are currently failing` inside `AB-1052-review-pack.md`, yet an early orchestrator script reported `READY FOR REVIEW` because it only checked `Test-Path review-pack.md`.
- **Root Cause**: Trusting LLM-generated markdown status instead of verifying compiler and test-runner exit codes directly in the orchestrator.
- **Permanent Fix**: Hardened `scripts/run-daemon.ps1` (`Test-WorktreeGates`) to reject any review pack containing `[BLOCKER]` and independently run `dotnet build --warnaserror`, `dotnet test`, `npm run lint`, and `ng build` before marking any branch ready.
