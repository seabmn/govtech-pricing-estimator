# 02 — Comprehensive Engineering Field Log & Lessons Learned (Deep Dive)

> **Purpose**: An unabridged, practitioner-level record of what was attempted, what failed, why it failed, and the exact architectural, prompt, and orchestration engineering required to make autonomous coding agents reliable on a multi-project `.NET 10` + `Angular` + `SQL Server 2025` estate.

---

## Chapter 1: Model Selection, Quota Physics & Rate-Limit Engineering

### 1.1 Local Open-Weight Models vs. Hosted Frontier Models
- **What We Tried**: Running local open-weight models (`Ollama` / `LM Studio`) to achieve zero external API dependency.
- **What Happened**: Local models succeeded on isolated single-file edits, but broke down across a 5-project `.NET` solution + `Angular` SPA—struggling with multi-file tool schemas, losing track of compiler diagnostics across iterations, and hallucinating file paths.
- **Lesson**: Autonomous multi-file engineering requires frontier-class tool-calling models. For Civica enterprise delivery, that means **GitHub Enterprise Copilot** (for interactive/PR workflows under existing seat licences) and **Azure OpenAI / Microsoft Foundry (UK South, Private Link, Zero Data Retention)** for unattended batch execution.

### 1.2 Empirical Quota Telemetry (`RPM`, `TPM`, and `RPD` Realities)
Testing against Google AI Studio's Free Tier exposed three interacting rate-limit ceilings that govern throughput far more than raw model speed:
- **`gemini-3-flash-preview` / `gemini-3.8-flash` (`5 RPM`, `250K TPM`, `20 RPD`)**: Exhausted an entire day's `20 RPD` allocation mid-investigation on a single bug (`AB#1060`). **Rule**: Low-RPD reasoning models must never drive multi-turn builder loops; reserve them strictly for single-pass architectural audits.
- **`gemini-2.5-flash-lite` (`10 RPM`, `250K TPM`, `20 RPD` on current tier)**: Too low in daily RPD and weaker on multi-file TypeScript/C# build-fix loops.
- **`gemini-3.5-flash-lite` & `gemini-3.1-flash-lite` (`15 RPM`, `250K TPM`, `500 RPD` each = `1,000` combined RPD)**: The workhorse pair. Each full-stack feature story consumes ~60–140 requests depending on test-fix loops, yielding **4–6 stories/day** when properly governed.
- **The 65% Daily Reserve Pattern (`325` requests/model)**: Consuming 100% of daily quota in an automated morning batch leaves zero capacity for afternoon defect triage or ad-hoc exploration. Capping the daemon at `65%` (`325` of `500` RPD) preserves ~350 requests/day for interactive sessions.

### 1.3 Why 7-Way Parallel Worktrees Failed (`0/7` Completed)
- **What We Tried**: Spawning 7 concurrent `git worktree` agents simultaneously to maximize wall-clock throughput.
- **What Happened**: All 7 agents read `AGENTS.md`, `.opencode/standards/*.md`, and the solution tree within the opening 10 seconds—colliding immediately on the `250,000 TPM` (Tokens Per Minute) and `15 RPM` ceilings (`0/7` completed).
- **Engineering Fix**:
  1. Switched to a **sequential priority daemon** (`scripts/run-daemon.ps1`) with 20–30 second inter-story cooldowns.
  2. Added automatic `429` model rotation (`3.5-flash-lite` ↔ `3.1-flash-lite`) and dynamic parsing of Google's `Please retry in XhYmZs` timestamp (+60s safety buffer) so the daemon sleeps across midnight Pacific Time (`08:02 GMT`) and resumes where it left off on disk.
  3. Kept `AGENTS.md` ruthlessly concise (~60 lines) because every tool turn re-sends system/instruction context against the `250K TPM` ceiling.

---

## Chapter 2: Prompt Engineering Evolution (From Mega-Prompts to Repository Governance)

### 2.1 Four Distinct Generations of Prompting
1. **Generation 1 — Inline Mega-Prompts (Fragile & Unscalable)**: Early prompts embedded 40+ lines of coding rules (Angular Signals, C# `decimal` rounding, Playwright selectors). Every new story required hand-tuning the prompt, and rules drifted across turns.
2. **Generation 2 — Versioned Repository Standards (`AGENTS.md` + `.opencode/standards/*.md`)**: Extracted recurring engineering rules into version-controlled Markdown files (`NET-01..05`, `ANG-01..10`, `UI-13..16`) so every agent session inherits identical guardrails automatically.
3. **Generation 3 — Executable Gherkin Specifications (`backlog/ready/*.md`)**: Replaced prose feature requests with structured `Feature` / `Scenario` Gherkin blocks. Because Gherkin maps 1:1 to xUnit `[Theory]` tests and Playwright E2E specs, ambiguity dropped sharply.
4. **Generation 4 — Minimalist Orchestration Pointers**: The runtime prompt shrank to a single parameterized instruction pointing to the backlog file and `AGENTS.md`—cleanly separating **Product Intent (Human PO)** from **Implementation & Verification (Agent + Repo Guardrails)**.

### 2.2 The 3-Outcome Gherkin Rule (Solving Silent Dead Buttons)
- **What Happened**: When specs only described the happy path (e.g., *"Add an Audit button on `/estimates`"* in `AB#1061`, or *"Add Run RACI Audit"* in `AB#1054`), agents implemented the API call and happy-path state—leaving buttons that silently did nothing on screen when `` was returned or when the output panel was omitted.
- **Fix**: Mandated **3-Outcome Behavioral Coverage** in `AGENTS.md`: every UI/API feature must specify and test **(1) Valid / Populated**, **(2) Empty / Zero-Records / Warning**, and **(3) Invalid / Forbidden (`400`/`403`/`409`)** outcomes.

---

## Chapter 3: Stopping Agent Thrashing & Process Hygiene on Windows

### 3.1 Hypothesis-Driven Debugging (`AB#1060`)
- **What Happened**: On `AB#1060` (GOV.UK notification banners), a builder agent looped 4 times making speculative edits to a failing Playwright test without reading browser console or network logs.
- **Fix**: Enforced the **Hypothesis-Driven Debugging Protocol** + **2-Strike Circuit Breaker** in `AGENTS.md`: on any test failure, the agent must capture runtime traces (`error-context.md`, HTTP status codes, DOM state), write 3–4 ranked hypotheses, isolate the root cause, and escalate cleanly if 2 targeted attempts fail.

### 3.2 Process, File-System & Database Hygiene on Windows
- **Ephemeral Per-Branch SQL Databases**: Running parallel or sequential branches against a single `GovTechEstimator` database caused EF Core `PendingModelChangesWarning` and schema collisions. Overriding `ConnectionStrings__DefaultConnection` per worktree (`GovTechEstimator_AB1089`) + `scripts/cleanup-merged.ps1` eliminated cross-branch DB drift.
- **Isolated `npm ci --prefer-offline` vs. Shared Junctions**: Sharing a single `node_modules` directory junction across worktrees risks cross-branch `package-lock.json` corruption; `npm ci --prefer-offline --no-audit` installs isolated dependencies from the local cache in ~10 seconds cleanly.
- **Banning `Start-Process` / `Invoke-Item` (`No External Window Spawning`)**: Agents calling `Start-Process` on Windows spawned stray `ng serve` terminal windows and `.ps1` file-association dialogs that stole desktop focus. Enforcing Playwright's built-in `webServer` inside `src/client` eliminated all popup windows.

---

## Chapter 4: Modernizing the Testing Pyramid for AI Agents

### 4.1 Why Mocked E2E (`page.route`) Hid Real Production Bugs
- **What Happened**: Early Playwright tests mocked `/api/**` routes to return fake `200 OK` JSON. Meanwhile, `AB#1051` seeded rate card `v1.0` with `IsLocked = true` and blocked `PUT` and `DELETE` on Draft estimates with `409 Conflict` (`AB#1088`)—a bug that passed every mocked E2E test and failed immediately on the first live human click.
- **Fix (`ANG-06`, `ANG-08`, `ANG-09`, `ANG-10`)**: Banned happy-path API mocks in Playwright. Every UI button must be clicked against the real `.NET` API and SQL database and assert numeric/DOM output across Valid, Warning/Empty, and Error outcomes.

### 4.2 Fitting AI Agents Into a 31,800-Test Enterprise Estate
- In large public-sector `.NET` estates (~9,500 strict single-method `Moq` unit tests + ~21,000 zero-mock real-DB API specifications + ~1,300 overnight Cucumber scenarios), letting AI agents dump permutations into browser tests balloons the 7-hour overnight bottleneck.
- Our architecture mirrors that enterprise discipline: **strict unit tests** for domain math, **zero-mock real-DB `WebApplicationFactory` tests (`AB#1085`)** for exhaustive route/verb/RBAC permutations in ~2 seconds, and **thin, parallel real-backend Playwright specs** for UI journeys and `axe-core` WCAG 2.2 AA verification.

---

## Chapter 5: Hard Verification Gates (Never Trusting Agent Self-Reports)
- **What Happened**: In `AB#1052`, an agent wrote `[BLOCKER] Tests are currently failing` inside `AB-1052-review-pack.md`, yet an early orchestrator script marked the branch `READY FOR REVIEW` merely because the markdown file existed on disk.
- **Fix**: `scripts/run-daemon.ps1` now enforces deterministic PowerShell gates (`Test-WorktreeGates`)—parsing `REVIEW_PACK.md` for `[BLOCKER]` markers and independently executing `dotnet build --warnaserror`, `dotnet test`, `npm run lint`, and `ng build` before any branch can be marked `READY FOR REVIEW`.

---

## Chapter 6: Concrete Engineering Artifacts (What Actually Made the Difference)

### 6.1 Automated EF Core Migration Safety Gate (`AB#1069`)
In a multi-branch workflow where AI agents generate EF Core migrations independently, an agent resolving a schema mismatch can accidentally generate destructive DDL (`DropColumn` or `DropTable`). Adding a deterministic source-scan test in `tests/Pricing.Tests/MigrationSafetyTests.cs` catches destructive operations in **< 200 ms** during `dotnet test`:

- Scans every migration created after `InitialCreate` for `.DropTable(`, `.DropColumn(`, `TRUNCATE TABLE`, and `DELETE FROM` (unless explicitly annotated with `[AllowDestructiveMigration]`).
- Fails `dotnet test` immediately if `EnsureDeleted(` appears anywhere in `Pricing.Infrastructure` or `Pricing.Api`.

### 6.2 Dynamic Quota-Reset Parsing & 65% Daily Reserve (`scripts/run-daemon.ps1`)
Hardcoding sleep timers or failing on `429` wasted hours and caused false escalations. Parsing Google's exact `Please retry in XhYmZs` response (+60s safety buffer) combined with a local `quota-state.json` counter capped at `65%` (`325` of `500` RPD per model) solved both problems cleanly.

---

## Chapter 7: Human-in-the-Loop Product Owner Workflow (Zero-IDE Governance)

A central question of this R&D study was whether a Technical Lead / Product Owner could steer full-stack software delivery **without manually editing C# or TypeScript in an IDE**. The empirical answer is **yes—provided the human invests their time in four high-leverage control points**:
1. **Writing Crisp 3-Outcome Gherkin Specs**: Defining **Valid**, **Empty/Warning**, and **Invalid/Forbidden** scenarios up front eliminates 80% of downstream rework.
2. **Inspecting Visual Review Packs (`REVIEW_PACK.md` + `.webm`)**: Automated tests verify assertions, whereas human visual review catches layout crowding, missing `govuk-frontend` JS initialization (`AB#1048`), unlabeled inputs (`AB#1067`), and silent empty buttons (`AB#1054`, `AB#1061`).
3. **Converting Every Live Defect Into a Repository Rule**: Rather than fixing a bug once in chat, every live discovery became a permanent standard (`ANG-06`..`ANG-10`, `UI-13`..`UI-16`) so future branches never repeat the mistake.
4. **Sequential Merging With Immediate Cleanup**: Merging one verified branch at a time (`dotnet build --warnaserror` + `dotnet test` after each merge) followed by `scripts/cleanup-merged.ps1` keeps `master` deployable at every commit.

---

## Chapter 8: Chronological Delivery Ledger (Waves 0–1 & Stabilization)
- **Foundation (`AB#1042`–`AB#1051`)**: Trilingual UK localization (`en-GB`, `cy-GB`, `gd-GB`), mobile-first responsive grid (`375x812`), SQL Server 2025 persistence, official `govuk-frontend` chrome, Clean Architecture + RBAC personas, and versioned immutable rate cards (`v1.0`).
- **Quality & Safety Hardening (`AB#1060`, `AB#1064`, `AB#1067`–`AB#1069`)**: Accessible GOV.UK notification banners, `SonarAnalyzer.CSharp` + `eslint-plugin-sonarjs` zero-warning gates, `NetArchTest.Rules` architecture boundaries, and non-destructive EF Core migration gates.
- **Live Review Defect Discovery (`AB#1087`–`AB#1090`)**: Human browser testing uncovered `409 Conflict` when updating/deleting Draft estimates linked to `v1.0` (`AB#1088`), WCAG 2.2.1 banner dismissal rules (`AB#1087`), untranslated banner keys (`AB#1089`), and GDS double-click + 10s extendable timeout cues (`AB#1090`).
