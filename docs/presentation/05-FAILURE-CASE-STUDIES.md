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
