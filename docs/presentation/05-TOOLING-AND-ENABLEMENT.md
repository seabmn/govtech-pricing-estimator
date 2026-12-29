# 05 — Enterprise Tooling Evaluation & Team Enablement Blueprint

> **Audience**: Engineering Managers, Platform Leads, and Delivery Squads adopting governed AI workflows

---

## 1. Enterprise Tooling Comparison Matrix (Civica Context)
| Tooling Approach | Best Use Case | Strengths | Restrictions / Fit at Civica |
|---|---|---|---|
| **GitHub Copilot Agent Mode / Coding Agent** | Day-to-day feature & defect delivery under existing Civica licences | **£0 extra token spend** (uses existing GitHub Enterprise seats); reads `AGENTS.md` & `.github/copilot-instructions.md` natively | Tied to GitHub Enterprise repository workflows & seat limits |
| **OpenCode CLI + Supervised Daemon** | Unattended multi-story batching, worktree isolation, automated quota failover | 100% model-agnostic; scriptable exit-code gates, idle watchdogs, and `STOP` sentinels; works with Azure OpenAI UK South ZDR | Requires client-funded API tokens or free-tier keys; CLI-first workflow |
| **GUI AI IDEs (VS Code / Cursor / Windsurf)** | Interactive pair-programming, inline diff hunk review, rapid UI styling | Immediate visual diff acceptance and interactive debugging | Human-in-the-loop per turn (does not run unattended overnight queues) |
| **Microsoft 365 Copilot (Enterprise Grounded)** | Authoring Gherkin specs & synthesizing `docs/presentation/*.md` into branded `.docx`/`.pptx` | Grounded in Civica SharePoint policies, brand templates & procedures; zero code leakage | Non-code authoring & executive synthesis layer feeding `backlog/ready/` |

---

## 2. Two Paths for Civica Engineers to Level Up
### Path A — Build It Yourself From Scratch (5-Step Self-Guided Kata)
1. **Pick a Bounded Sandbox Domain** using 100% synthetic data.
2. **Run a Single Feature With a Plain Prompt** and observe drift (rounding errors, missing GDS labels, mocked tests).
3. **Extract Concise Repository Rules** into `AGENTS.md` and `.github/copilot-instructions.md` instead of writing longer prompts.
4. **Adopt 3-Outcome Gherkin Specs** (`Valid`, `Empty/Warning`, `Invalid`) to eliminate silent dead buttons.
5. **Enforce Deterministic Exit-Code & Architecture Gates** (`TreatWarningsAsErrors`, `NetArchTest` / `dependency-cruiser`, non-destructive migration checks, and `- [x]` human sign-off before merge).

### Path B — Start Fast From `govtech-agentic-starter`
1. **Clone `govtech-agentic-starter`** (pre-wired with `AGENTS.md`, `.github/copilot-instructions.md`, `.opencode/standards/`, `scripts/run-daemon.ps1`, `scripts/merge-branch.ps1`, `scripts/cleanup-merged.ps1`, and `tests/harness.tests.ps1`).
2. **Configure Your Free Google AI Studio Key (or Azure OpenAI / GitHub Copilot)**:
   - Create a key in Google AI Studio (`https://google.com`) and store it in your Windows User environment (`GEMINI_API_KEY` and `GOOGLE_GENERATIVE_AI_API_KEY`)—never in Git.
3. **Customize `backlog/queue.json`**: Set `projectName`, `dbPrefix`, and stack-specific `gateCommands` (`.NET 10 + Angular`, `React/Node`, `PHP/Laravel`, or `Python/FastAPI`).
