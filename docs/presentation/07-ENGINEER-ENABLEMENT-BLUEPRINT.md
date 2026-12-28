# 07 — Engineer Enablement Blueprint: Two Paths to Level Up

> **Philosophy**: Autonomous software engineering is a skill best learned by doing. Staff can either build intuition from first principles on a small sandbox or start immediately from our pre-hardened starter repository (`govtech-agentic-starter`) and adapt it to a new business domain.

---

## Path A — Build It Yourself From Scratch (The 5-Step Self-Guided Kata)
Ideal for engineers and Product Owners who want to understand *why* each guardrail exists before scaling up:
1. **Step 1 — Pick a Bounded Sandbox Domain**: Choose an internal tool or side-project with clear business math, a database, and a UI—using synthetic data only.
2. **Step 2 — Start With a Single Feature & Observe Drift**: Run an agent (`GitHub Copilot` or `OpenCode`) with a plain prompt and watch what happens when rules aren't codified (inconsistent rounding, missing accessibility labels, mocked tests).
3. **Step 3 — Extract Your First `AGENTS.md` & Standards**: Convert every review correction into a concise rule in `AGENTS.md` / `.github/copilot-instructions.md` rather than writing longer prompts.
4. **Step 4 — Shift to 3-Outcome Gherkin Specs**: Write `Feature`/`Scenario` specs covering **Valid**, **Empty/Warning (`[]`)**, and **Invalid (`400`/`403`/`409`)** outcomes—eliminating silent "dead buttons."
5. **Step 5 — Add Hard Exit-Code & Architecture Gates**: Enforce `TreatWarningsAsErrors`, architecture boundary rules (`NetArchTest` / `dependency-cruiser`), non-destructive migration checks, and real-DB API tests so you never rely on agent self-certification.

---

## Path B — Start Fast From the Proven Template (`govtech-agentic-starter`)
Ideal for squads starting a new business domain who want all hard-won lessons solved on Day 1:
1. **Bootstrap the Repo**: Clone `govtech-agentic-starter` (contains `AGENTS.md`, `.github/copilot-instructions.md`, `.opencode/standards/`, `scripts/run-daemon.ps1`, `scripts/reset-dev-db.ps1`, `scripts/cleanup-merged.ps1`, and `docs/ARCHITECTURE-BLUEPRINT.md`).
2. **Configure Your Tech Stack (`backlog/queue.json`)**:
   - Set `projectName` and `dbPrefix` for automatic per-branch database isolation (`<Project>_ABXXXX`).
   - Update `gateCommands` for your stack (`.NET 10 + Angular`, `React / TypeScript`, `PHP 8.4 / Laravel`, or `Python / FastAPI`) and choose your persistence rules (`SQL Server` / `PostgreSQL` or `Azure Cosmos DB` additive schema versioning).
3. **Connect Your Backlog Source**: Keep Gherkin specs in `backlog/ready/*.md`, or connect **Azure DevOps Boards (`@azure-devops/mcp`)** / **GitHub Enterprise Issues (`github-mcp-server`)** filtered by an explicit `agent-ready` tag, pre-downloading attached defect screenshots and UX mockups into `backlog/assets/<ID>/`.
4. **Run With Human-in-the-Loop Sign-Off**: Execute via GitHub Enterprise Copilot seats for interactive work or the unattended priority daemon for queued stories—merging to `master` only after inspecting `REVIEW_PACK.md` screenshots and `.webm` walkthroughs.
