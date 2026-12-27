# 02 — The Learning Journey: Missteps, Iteration & Empirical Breakthroughs

Autonomous coding is not magic; early runs failed in predictable ways until engineering guardrails were built around the agents.

## 1. Local LLMs vs. Cloud Frontier Lite Models
- **What Happened**: Initial experiments with local open-weight models struggled with multi-file tool-calling, context window retention across 4 `.NET` projects + Angular, and iterative compiler error resolution.
- **Pivot**: Switching to hosted frontier Lite models (`gemini-3.5-flash-lite` and `gemini-3.1-flash-lite`) unlocked reliable multi-file tool execution in a £0.00 personal sandbox, while validating a model-agnostic architecture ready for enterprise Azure OpenAI / GitHub Copilot tenants.

## 2. The 7-Way Parallel Crash (`TPM` & `RPM` Collisions)
- **What Happened**: Launching 7 worktrees simultaneously caused all 7 agents to read the codebase in the first 10 seconds, colliding immediately on per-minute token (`TPM`) ceilings (`0/7` completed).
- **Solution**: Replaced parallel bursts with a **sequential queue**, 30-second cooldowns, automatic `429` model failover (`3.5-flash-lite` ↔ `3.1-flash-lite`), and explicit `Test-Path` verification of output artifacts.

## 3. Prompt Engineering Evolution (From Mega-Prompts to Repository Governance)
- **Stage 1 — Bloated Manual Prompts**: Early prompts contained long technical instructions (Angular Signals, Playwright `page.route` mocking, C# `decimal` rounding). This was unsustainable for a Product Owner and couldn't scale.
- **Stage 2 — Extracting Rules into `AGENTS.md` & `.opencode/standards/`**: Every recurring bug was turned into a permanent, version-controlled standard (`ANG-06`, `UI-13`, `UI-14`, `ANG-07`), keeping live context lean while ensuring every future agent inherited the lesson.
- **Stage 3 — Executable Gherkin Specs (`backlog/ready/`)**: Shifting requirements into structured `Feature` / `Scenario` Gherkin blocks eliminated ambiguity and mapped 1:1 to automated tests.
- **Stage 4 — Minimalist Orchestration Prompts**: Prompts shrank to a single parameterized pointer (`"Complete backlog item <spec> following AGENTS.md and .opencode/standards/*.md"`), separating *what to build* (Human PO) from *how to build it* (Repo Governance + Agent).

## 4. Stopping Agent Thrashing: Hypothesis-Driven Debugging
- **What Happened**: On `AB#1060` (notification banners), a builder model looped 4 times making speculative edits to a failing Playwright test without inspecting browser telemetry.
- **Solution**: Mandated the **Hypothesis-Driven Debugging Protocol** in `AGENTS.md`—requiring agents to capture console/network/DOM traces (`error-context.md`), rank 3–4 falsifiable hypotheses, and empirically isolate the root cause first. It solved the issue on the very next pass.

## 5. Catching "Green Tests, Broken UI"
- Human visual inspection of `REVIEW_PACK.md` Before/After screenshots caught subtle failures that automated unit tests missed: missing `govuk-frontend` JS initialization (`AB#1048`), `502 Bad Gateway` proxy screenshots masquerading as "After" states (`AB#1060`), and unlabeled inputs that passed `axe-core` while failing GDS visibility rules (`AB#1067` / `UI-13`).
