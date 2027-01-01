# 09 — January 4, 2027 Interim R&D Checkpoint (For Leadership Review)

> **Purpose**: Mid-point progress brief ahead of the January 11, 2027 readout—sharing live hosted proof, verified Day 1–6 engineering results, and options for directing the final week of exploration (Jan 4–10).

## 1. Live Hosted Demo & Reusable Assets
- **Live Azure Environment (UK South)**: `<YOUR_AZURE_APP_URL>` (hosted on personal Visual Studio Enterprise Azure allowance; 100% synthetic GovTech data).
- **Reusable Starter Template (`govtech-agentic-starter`)**: Stack-adaptable template repo (`.NET`, `React`, `PHP`, `Python`, SQL & Cosmos DB) ready for any Civica squad to clone.

## 2. Verified Findings (Days 1–6: What Works vs. What Breaks)
- **Governance Beats Mega-Prompts**: 3 universal rules in `AGENTS.md` + scoped `.opencode/standards/` + 3-outcome Gherkin specs outperform monolithic prompts and transfer directly to GitHub Enterprise Copilot.
- **Design-First & Backend/Frontend Story Slicing Proven**: Locking a shared Design System (`AB-1000A..C`) + interactive Desktop/Mobile HTML mockups before coding eliminated 1994 wireframe layouts, and splitting complex features into `Backend` + `Frontend` slices (`AB-1052A` + `AB-1052B` Margin Sandbox, `AB-1101` Draft Rate Cards, `AB-1100` Re-Pricing) dramatically improved completion rates and dual-viewport E2E `.webm` verification.
- **Deterministic Guardrails Catch Real Defects**: Automated `SonarAnalyzer`, `NetArchTest` architecture boundaries, non-destructive EF migration gates, fail-closed multimodal `review-gate` frame audits, and zero-mock real-DB API specs caught real defects (`409 Conflict` on locked rate cards, silent empty audit buttons, destructive DDL) before merge.
- **Empirical Quota & Throughput Reality**: Free-tier rate limits (`500 RPD` / `250K TPM`) proved the harness at **£0.00 spend** (6–8 stories/day in Greenfield Wave 0; 1–2 stories/day in Brownfield Wave 1 integration), confirming why enterprise delivery pairs GitHub Enterprise Copilot seats with client-funded Azure OpenAI (UK South, ZDR).

## 3. How Would You Like to Direct the Final Week (Jan 4–10)?
1. **Option A — Real Civica Scenario Stress-Test**: Give me a representative problem/assignment (e.g., legacy `.NET Framework` feature migration, specific GDS/security rule, or Cosmos DB adapter) to run through the harness.
2. **Option B — GitHub Copilot Agent Mode Comparison**: Benchmark how GitHub Copilot Agent Mode performs against the exact same `AGENTS.md` + Gherkin specs.
3. **Option C — Deeper Assurance & CI Gates**: Focus the final week on mutation testing (`Stryker.NET`), RBAC audit exports, and team enablement katas (`04-TOOLING-AND-ENABLEMENT.md`).