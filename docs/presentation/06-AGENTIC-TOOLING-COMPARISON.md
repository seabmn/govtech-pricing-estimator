# 06 — Agentic Tooling Evaluation: OpenCode CLI vs. GUI IDEs & Enterprise Agents

## Why OpenCode CLI Was Chosen for This R&D Harness
1. **Headless Scriptability & Unattended Batching**: OpenCode runs natively via `opencode run -m <provider/model> --dir <worktree> "<prompt>"`, allowing PowerShell daemons (`scripts/run-daemon.ps1`) to orchestrate isolated `git worktrees`, enforce hard build/test exit-code gates, and sleep across API quota resets unattended—impossible in GUI-only chat panels.
2. **100% Provider & Model Agnosticism**: Switching between local Ollama/LM Studio models, Google AI Studio, GitHub Copilot, or enterprise Azure OpenAI / Microsoft Foundry (UK South, ZDR) requires changing a single `provider/model` string rather than migrating IDEs.
3. **Zero IDE Lock-In for Non-Coding Product Owners**: A Product Owner can drive full-stack delivery from Gherkin specs and `REVIEW_PACK.md` dossiers without configuring VS Code extensions or manually editing source files.

## Honest Restrictions & Limitations of Headless CLI Runners
- **No Inline Diff Hunk Acceptance UI**: Unlike VS Code Copilot Edits or Cursor, headless CLI runs apply edits directly to the worktree branch—making post-run `git diff --stat`, `REVIEW_PACK.md` screenshots, and automated `SonarAnalyzer`/`NetArchTest` gates mandatory.
- **Process & Window Hygiene on Windows**: Without explicit guardrails in `AGENTS.md`, CLI agents on Windows can spawn background `Start-Process` terminals that steal desktop focus—solved by enforcing Playwright's built-in `webServer` lifecycle.
- **Context Management Discipline**: Long multi-turn CLI sessions accumulate tool output (`TPM`), requiring terse `AGENTS.md` files and concise test reporters (`--verbosity quiet` / `list`).

## Enterprise Tooling Comparison Matrix (Civica Context)
| Tooling Approach | Best Use Case | Strengths | Restrictions / Fit at Civica |
|---|---|---|---|
| **OpenCode CLI + PowerShell Daemon** | Unattended multi-story batching, worktree isolation, automated quota failover | Model-agnostic, scriptable exit-code gates, works with Azure OpenAI ZDR | Requires client-funded API tokens or local endpoints; CLI-first workflow |
| **GitHub Copilot Agent Mode / Coding Agent** | Day-to-day feature/defect delivery under existing Civica licences | **£0 extra token spend** (uses existing GitHub Enterprise seats), reads `AGENTS.md` & `.github/copilot-instructions.md` natively | Tied to GitHub Enterprise repository workflows & seat limits |
| **GUI AI IDEs (VS Code / Cursor / Windsurf)** | Interactive pair-programming, visual diff inspection, rapid UI tweaking | Immediate inline diff review, interactive debugging | Human-in-the-loop per turn (does not run unattended overnight queues) |
| **M365 Copilot (Enterprise Grounded)** | Drafting Gherkin specs, bid policies & converting `REVIEW_PACK.md` / `docs/presentation/*.md` into branded `.docx`/`.pptx` | Grounded in Civica SharePoint, brand templates & procedures; zero code leakage | Non-code authoring & executive synthesis layer (feeds `backlog/ready/`) |
