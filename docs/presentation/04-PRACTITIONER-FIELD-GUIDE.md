# 04 — Practitioner Field Guide: Quota Physics, Anti-Thrashing & Testing Pyramid

> **Audience**: Software Engineers, Tech Leads, DevOps Engineers, and QA Automation Engineers  
> **Organization**: Ordered thematically by engineering problem domain (not chronological trial-and-error).

---

## 1. Model Selection & Quota Physics (`RPM`, `TPM`, `RPD`)
- **Frontier Tool-Calling Models Required**: Local open-weight models (`Ollama` / `LM Studio`) handled single-file edits but broke down across a 5-project `.NET 10` + `Angular` solution. Frontier tool-calling models (`GitHub Enterprise Copilot`, `Azure OpenAI UK South`, `gemini-3.5-flash-lite` / `gemini-3.1-flash-lite`) are required for reliable multi-file build-fix loops.
- **Why 7-Way Parallel Worktrees Failed (`0/7` Completed)**: Seven concurrent workers read `AGENTS.md` and the codebase simultaneously in the first 10 seconds, colliding on `250K TPM` and `15 RPM` limits. **Rule**: Run **1 story sequentially** with cooldowns and automatic `429` model rotation.
- **Reserve Low-RPD Reasoning Models for Single-Pass Audits**: Models with `20 RPD` (`gemini-3-flash-preview`) exhaust an entire day's quota mid-bug; route builder loops to high-RPD models (`450/500 RPD` cap).
- **Why Azure GPU Containers Are Economically Unviable for Personal Credits**: Hosting Ollama on a UK South GPU container (~£0.80–£3.00/hr) burns a monthly Visual Studio Enterprise credit in 1–2 days, while CPU containers take 3–4 hours per story. Keep inference on £0.00 Google AI Studio or GitHub Copilot seats and spend Azure credits strictly on hosting the live demo app.

## 2. Stopping Agent Thrashing & Windows Process Hygiene
- **Hypothesis-Driven Debugging (`AB#1060`)**: On any test failure, capture browser/API telemetry (`error-context.md`, HTTP status codes, DOM state), write 3–4 ranked falsifiable hypotheses, and escalate cleanly after 2 failed attempts instead of making blind speculative edits.
- **Supervised Child Processes (`Invoke-OpenCodeSupervised`)**: Spawning `opencode` via `Start-Process -PassThru` with live `stderr`/`stdout` streaming, 2-second `overnight-logs\STOP` polling, a **180s idle-stall watchdog**, and a **25m wall-clock cap** eliminates hung background servers and stranded `in_progress` queue items.
- **Zero-Token Handoff Snapshots (`specs/reviews/<ID>-handoff.md`)**: Generated automatically by PowerShell on every pause, retry, or escalation (capturing `git status -s` and the last 35 log lines) so resumed sessions pick up immediately without burning tokens re-discovering state.
- **Ephemeral SQL Databases & Playwright `webServer`**: Isolate each worktree on `<Project>_ABXXXX` + isolated `API_PORT`/`E2E_PORT`, and let Playwright's `webServer` array boot `.NET` and `ng serve` cleanly without external popup terminals.

## 3. Modernizing the Testing Pyramid for AI Agents
- **Ban Happy-Path Mocks in E2E (`AB#1088`)**: Mocked Playwright routes (`page.route`) returned fake `200 OK` JSON and completely hid a real `HTTP 409 Conflict` bug when re-saving Draft estimates linked to locked rate card `v1.0`. Run Valid and Empty scenarios against the live `.NET` API + SQL Server; mock only `403`/`500` error states.
- **Unified Captioned Walkthroughs (`UI-10`)**: Record one continuous `1280x800` `.webm` walkthrough per story (`specs/reviews/videos/<id-lower>.webm`) with `top: 12px` captions (`2500ms` holds) and a `SHA-256` provenance manifest (`<id-lower>-manifest.json`).
