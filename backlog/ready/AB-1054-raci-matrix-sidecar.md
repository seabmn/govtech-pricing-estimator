# AB#1054 — Structured GovTech RACI Matrix + Rule & AI Sidecar Auditor
- **Priority**: P2 | **Sponsor**: Assurance Lead | **Status**: Ready (Depends on `AB#1050`)
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`
## Requirements
1. Add a new routed page `/raci` (**RACI & Governance**) in `app.routes.ts` and the primary GOV.UK navigation bar (localized in `en-GB`, `cy-GB`, `gd-GB`).
2. Provide a drag-and-drop (plus keyboard `+ Add` accessible button) catalog of standard GovTech deliverables (*Discovery Findings Report*, *DPIA & Security Accreditation*, *Alpha Prototype*, *Beta GDS Service Assessment*, *Live Service Transition*) where each row assigns **R** (Responsible), **A** (Accountable), **C** (Consulted), and **I** (Informed) globally across the Estimate as a whole (across all SFIA roles allocated anywhere in the estimate) and persists to SQL Server 2025.
3. Build a **RACI Sidecar Auditor** (`POST /api/estimates/{id}/raci/audit`) backed by deterministic domain rules + optional AI review that flags:
   - Missing `Accountable (A)` owner on any deliverable
   - Multiple `Accountable (A)` owners (violating single-point accountability)
   - Roles assigned `R`/`A` with `0` allocated days in the Estimate Builder
   - Missing mandatory GovTech deliverables (e.g., no Security Accreditation before Live)
## Acceptance Criteria
- RACI matrix persists to SQL Server 2025 per estimate and audits cleanly via API and GOV.UK sidecar panel.
- Passes `1280x800` and `375x812` Playwright + `axe-core` WCAG 2.2 AA scans.

