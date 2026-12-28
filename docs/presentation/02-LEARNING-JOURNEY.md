# 02 — The Learning Journey: Missteps, Iteration & Empirical Breakthroughs

> **Context**: Conducted as a £0.00 personal R&D study on synthetic data to master autonomous software delivery from the perspective of a non-IDE Product Owner / Technical Lead—and to design the operational guardrails required before scaling AI coding agents in a regulated UK public-sector environment.

## Phase 1: The Local LLM Dead-End & Model Routing Economics
- **What Happened**: Initial tests using local open-weight models failed on multi-file tool-calling, C# compiler error loops, and context retention across a 5-project `.NET 10` + `Angular` solution.
- **Pivot & Quota Discovery**: Moving to hosted frontier Lite models (`gemini-3.5-flash-lite` and `gemini-3.1-flash-lite`) unlocked reliable multi-file execution, while exposing three distinct rate-limit ceilings on free-tier APIs:
  - **Low-RPD Reasoning Models (`gemini-3-flash-preview` @ 20 RPD)**: Exhausted their entire daily quota mid-investigation on a single bug—proving they must be reserved strictly for single-pass audits, never multi-turn builder loops.
  - **High-RPD Lite Models (`3.5-flash-lite` & `3.1-flash-lite` @ ~1,000 RPD each)**: Provided ~2,000 combined daily requests, sustaining **4–6 complete full-stack stories per day** (~120–160 requests/story including build, test, lint, E2E, and code review).

## Phase 2: The 7-Way Parallel Crash (`TPM` & `RPM` Collisions)
- **What Happened**: Launching 7 concurrent `git worktree` agents simultaneously caused all 7 to read `AGENTS.md`, `.opencode/standards/*.md`, and the codebase in the opening 10 seconds—colliding immediately on per-minute token (`TPM`) ceilings (`0/7` completed).
- **Engineering Fix**:
  1. Replaced parallel bursts with a **sequential worker queue** + 30-second cooldowns between stories.
  2. Built automatic `429` model failover (`gemini-3.5-flash-lite` ↔ `gemini-3.1-flash-lite`) with 45-second backoff.
  3. Added deterministic artifact checks (`Test-Path specs/reviews/AB-XXXX-review-pack.md`) so the orchestrator never falsely reports an incomplete run as `READY FOR REVIEW`.
  4. Eliminated redundant LLM `@code-reviewer` passes on pure UI fixes already covered by ESLint + Playwright + `axe-core` (`-40%` RPD burn per story).

## Phase 3: Prompt Engineering Evolution (From Mega-Prompts to Repository Governance)
- **Stage 1 — Fragile Mega-Prompts**: Early prompts embedded long technical instructions (Angular Signals, Playwright `page.route` mocking, C# `decimal` rounding). This required manual prompt crafting on every turn and could not scale.
- **Stage 2 — Extracting Rules into `AGENTS.md` & `.opencode/standards/`**: Every recurring defect was converted into a version-controlled standard (`ANG-06`, `UI-13`, `UI-14`, `ANG-07`) while keeping `AGENTS.md` terse to minimize per-turn input tokens (`TPM`).
- **Stage 3 — Executable Gherkin Specifications (`backlog/ready/`)**: Shifting requirements into structured `Feature` / `Scenario` Gherkin blocks eliminated ambiguity and mapped 1:1 to xUnit `[Theory]` and Playwright E2E specs.
- **Stage 4 — Minimalist Orchestration Prompts**: Prompts shrank to a single parameterized command (`"Complete backlog item <spec> following AGENTS.md and .opencode/standards/*.md"`), cleanly separating **Product Intent (Human PO)** from **Implementation & Verification (Agent + Repo Guardrails)**.

## Phase 4: Stopping Agent Thrashing (Hypothesis-Driven Debugging)
- **What Happened**: On `AB#1060` (GOV.UK notification banners), a builder model looped 4 times making speculative edits to a failing Playwright test without inspecting browser runtime logs.
- **Engineering Fix**: Mandated the **Hypothesis-Driven Debugging Protocol** in `AGENTS.md` alongside a **2-Strike Circuit Breaker**—forcing agents to capture console/network/DOM traces (`error-context.md`), rank 3–4 falsifiable hypotheses, and empirically isolate the root cause before editing code. `AB#1060` passed `17/17` E2E tests on the very next pass.

## Phase 5: Catching "Green Tests, Broken UI" & Protecting Live Data
- Human review of `REVIEW_PACK.md` Before/After screenshots caught three real issues that automated unit tests missed: missing `govuk-frontend` JS initialization (`AB#1048`), a `502 Bad Gateway` proxy error captured as `after.png` (`AB#1060`), and an unlabeled Estimate Title input that passed `axe-core` while failing GDS visibility standards (`AB#1067` / `UI-13`).
- To prevent multi-branch database drift and live data loss on Azure deployment, added `MigrationSafetyTests.cs` (`AB#1069`), `NetArchTest.Rules` (`AB#1068`), `scripts/reset-dev-db.ps1`, and `scripts/cleanup-merged.ps1`.
