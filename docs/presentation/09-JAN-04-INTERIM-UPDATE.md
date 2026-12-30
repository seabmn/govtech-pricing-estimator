# 09 — January 4, 2027 Interim R&D Checkpoint (For Leadership Review)

> **Purpose**: Mid-point progress brief ahead of the January 11, 2027 readout—sharing live hosted proof, empirical lessons learned, and options for directing the final week of exploration (Jan 4–10).

## 1. Live Hosted Demo & Reusable Assets
- **Live Azure Environment (UK South)**: `<YOUR_AZURE_APP_URL>` (hosted on personal Visual Studio Enterprise Azure allowance; 100% synthetic GovTech data).
- **Reusable Starter Template (`govtech-agentic-starter`)**: Stack-adaptable template repo (`.NET`, `React`, `PHP`, `Python`, SQL & Cosmos DB) ready for any Civica squad to clone.

## 2. Mid-Point Findings (What Works vs. What Breaks)
- **Governance Beats Mega-Prompts**: 60 lines of versioned `AGENTS.md` + `.opencode/standards/` rules + 3-outcome Gherkin specs outperform inline prompts and transfer directly to GitHub Enterprise Copilot.
- **Deterministic Guardrails Are Non-Negotiable**: Automated `SonarAnalyzer`, `NetArchTest` architecture boundaries, non-destructive EF migration gates, and zero-mock real-DB API specs caught real defects (`409 Conflict` on locked rate cards, silent empty audit buttons, destructive DDL) before merge.
- **Empirical Quota & Throughput Reality**: Free-tier rate limits (`500 RPD` / `250K TPM`) proved the harness at £0.00 cost (~5–8 governed stories/day sequentially), confirming why enterprise delivery pairs GitHub Enterprise Copilot seats with client-funded Azure OpenAI (UK South, ZDR).

## 3. How Would You Like to Direct the Final Week (Jan 4–10)?
1. **Option A — Real Civica Scenario Stress-Test**: Give me a representative problem/assignment (e.g., legacy `.NET Framework` feature migration, specific GDS/security rule, or Cosmos DB adapter) to run through the harness.
2. **Option B — GitHub Copilot Agent Mode Comparison**: Benchmark how GitHub Copilot Agent Mode performs against the exact same `AGENTS.md` + Gherkin specs.
3. **Option C — Deeper Assurance & CI Gates**: Focus the final week on mutation testing (`Stryker.NET`), RBAC audit exports, and team enablement katas (`07-ENGINEER-ENABLEMENT-BLUEPRINT.md`).

## 4. Day-4 Architectural Pivot (`pivot-v1-design-first-agents` — Active Experiment)
- **What Triggered the Pivot**: By Day 4, single-shot full-stack execution hit a brownfield quality wall—burning free-tier RPD on UI rework loops (`AB-1054`, `AB-1096`) because lightweight models were forced to invent DB schemas, REST APIs, and visual layouts on the fly while coding.
- **Current Experiment (Under Evaluation)**: Shifted to a **Design-First Maker–Critic Pipeline** (3-rule `AGENTS.md`, scoped standards, single rationale-backed DB/API blueprints, up to 3 comparable Desktop/Mobile HTML prototypes with human pick/remix before coding, and auto-merge of verified slices into `epic/*`). Tomorrow's metrics will confirm whether this improves net merged velocity or needs simplification.
