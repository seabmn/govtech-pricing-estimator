# 05 — Engineering Failure Case Studies (Root Cause & Guardrail Fixes)

## Case Study 1: Retry Thrashing on Speculative Edits (`AB#1060`)
- **Symptom**: Builder agent looped 4 times editing Playwright selectors for GOV.UK notification banners without checking browser runtime logs.
- **Fix**: Mandated **Hypothesis-Driven Debugging** + **2-Strike Circuit Breaker** in `AGENTS.md`.

## Case Study 2: 7-Way Parallel Worktree Crash (`250K TPM` & `15 RPM` Collision)
- **Symptom**: Launching 7 concurrent worktrees caused `0/7` completions within 10 seconds due to simultaneous context reads.
- **Fix**: Replaced parallel bursts with sequential `scripts/run-daemon.ps1` + cooldowns + 65% daily cap.

## Case Study 3: "Green Unit Tests, Broken UI" (`AB#1048` & `AB#1067`)
- **Symptom**: Unit tests and `axe-core` passed while `govuk-frontend` JS initialization was missing (`AB#1048`) and Estimate Title lacked a visible `<label>` (`AB#1067`).
- **Fix**: Enforced visual `REVIEW_PACK.md` Before/After inspection + `UI-13` visible GDS labels.

## Case Study 4: EF Core `ModelSnapshot` Merge Collisions
- **Symptom**: Parallel branches adding migrations conflicted on `EstimatorDbContextModelSnapshot.cs`.
- **Fix**: Added EF Core Snapshot Conflict Rule in `AGENTS.md` (regenerate snapshot via `dotnet ef migrations add` after merging `master`).

## Case Study 5: Destructive Migration Risk on Shared Databases (`AB#1069`)
- **Symptom**: Multi-branch schema drift risked `DropColumn` / `EnsureDeleted()` data loss.
- **Fix**: Added `MigrationSafetyTests.cs`, `AutoMigrateOnStartup = false` in production config, and ephemeral `GovTechEstimator_ABXXXX` databases.

## Case Study 6: Windows Process & File-Association Popups (`AB#1089`)
- **Symptom**: Agents calling `Start-Process` spawned stray `ng serve` terminals and `.ps1` dialogs that stole desktop focus.
- **Fix**: Added **No External Window Spawning** rule in `AGENTS.md` enforcing Playwright's built-in `webServer`.

## Case Study 7: The `409 Conflict` Trap on Draft Estimates (`AB#1051` -> `AB#1088`)
- **Symptom**: Creating and saving a new estimate succeeded (`201 Created`), but adding a second role and clicking **Save Estimate** again—or clicking **Delete** on `/estimates`—failed with `HTTP 409 Conflict`.
- **Root Cause**: `AB#1051` seeded rate card `v1.0` with `IsLocked = true` and mistakenly blocked `UpdateEstimateAsync` and `DeleteEstimateAsync` whenever `rateCardVersion.IsLocked` was true. Mocked Playwright tests (`page.route`) returned fake `200 OK` responses and completely missed the bug.
- **Fix**: Banned happy-path API mocks in Playwright (`ANG-06` / `ANG-09`) and mandated real-database lifecycle tests (`Create -> Add Resource -> Re-Save -> Delete`) against the seeded `v1.0` rate card.

## Case Study 8: Silent "Dead Buttons" on Empty Audit Responses (`AB#1054` & `AB#1061`)
- **Symptom**: Clicking **Run RACI & AI Audit** (`AB#1054`) or **Audit** (`AB#1061`) sent valid HTTP requests (`200 OK`), yet nothing appeared on screen.
- **Root Cause**: Specs only described the happy path; components stored the API response in signals without rendering an output panel or an empty-state message (`govuk-inset-text`) when `[]` was returned.
- **Fix**: Added **3-Outcome Behavioral Coverage** (`Valid`, `Empty/Warning`, `Invalid`) to `AGENTS.md` and `ANG-10` to `.opencode/standards/angular-ui.md`.

## Case Study 9: Agent Self-Certification vs. Deterministic Exit-Code Gates (`AB#1052`)
- **Symptom**: An agent wrote `[BLOCKER] Tests are currently failing` inside `AB-1052-review-pack.md`, yet an early orchestrator script reported `READY FOR REVIEW` because it only checked `Test-Path review-pack.md`.
- **Root Cause**: Trusting LLM-generated markdown status instead of verifying compiler and test-runner exit codes directly in the orchestrator.
- **Fix**: Hardened `scripts/run-daemon.ps1` (`Test-WorktreeGates`) to reject any review pack containing `[BLOCKER]` and independently run `dotnet build --warnaserror`, `dotnet test`, `npm run lint`, and `ng build` before marking any branch ready.

## Case Study 10: Mini-Model Thrashing vs. Harness & Governance Design (Dec 28, 2026)
- **Symptom:** Lightweight mini models (gpt-4o-mini / gpt-4.1-mini) spent extra turns retrying Edit patches on CRLF mismatches and running Playwright against unstarted backend ports.
- **Root Causes:** (1) Bloated, contradictory Markdown rules across AGENTS.md and ngular-ui.md; (2) Windows CRLF line endings; (3) Hardcoded proxy port 5194 colliding across parallel workers.
- **Fixes:** Refactored AGENTS.md to concise persona/invariants, enforced LF line endings via .gitattributes, isolated per-story API_PORT + E2E_PORT + SQL Server databases, and standardized on live full-stack .webm walkthrough videos with 2500ms readable captions placed at 	op: 12px.

## Case Study 11: Supervised Child Processes, `STOP` Sentinels & Zero-Token Handoffs (Dec 29, 2026)
- **Symptom:** Blocking `opencode run` calls could hang silently if a subagent spawned a background server, `Ctrl + C` left queue items stranded in `in_progress`, and OpenCode's Gemini adapter occasionally exited mid-session (`Requests ending with a model turn are not supported`), wiping in-memory conversation context.
- **Fix:** Replaced blocking execution with `Invoke-OpenCodeSupervised` (2-second `overnight-logs/STOP` cooperative abort polling, 180s output-idle stall watchdog, 15m wall-clock timeout, live `stderr`/`stdout` streaming), wrapped the worker loop in `try/catch/finally` crash recovery with `[System.IO.File]::Replace` transactional queue writes, added `SHA-256` video provenance manifests, and generated zero-token `specs/reviews/<ID>-handoff.md` snapshots on every pause, retry, or escalation.


