# GovTech Pricing Estimator — Product Backlog

## Definition of Ready (DoR)
A backlog item may move from `backlog/ideas/` to `backlog/ready/` ONLY when it defines:
1. **Business Sponsor & Priority** (`P0` Blocker, `P1` High, `P2` Medium, `P3` Low)
2. **Clear Architectural Blast Radius** (affected layers/projects and dependencies)
3. **Testable Acceptance Criteria** (domain invariants, RBAC rules, localization `en-GB`/`cy-GB`/`gd-GB`, WCAG 2.2 AA)
4. **Verification Gate Requirements** (xUnit domain/integration tests + Playwright E2E)
5. **Granular Resource-Action RBAC Across All Personas**: Never rely on a coarse global CanSave flag. Specify explicit Resource.Action permission keys per page/feature (e.g., Estimates.Write, Estimates.Delete, Raci.Write, RateCards.Publish, Estimates.Approve, Exports.Internal) plus MaxDiscount, and verify all seeded personas (BidViewer, DeliveryManager, CommercialDirector).

## Active Board
| ID | Title | Priority | Sponsor | Status | Location |
|---|---|---|---|---|---|
| `AB#1049` | Fix Save Estimate Proxy (`404`) & Expand SFIA Roles | P0 | Delivery Ops | In Progress | `specs/changes/AB-1049-fix-save-and-roles.md` |
| `AB#1050` | Enterprise Architectural Hardening (Rich Aggregates, Clean Controllers, `X-Active-Persona` Policy) | P1 | Principal Architect | Ready | `backlog/ready/AB-1050-enterprise-architecture.md` |
| `AB#1051` | Versioned & Immutable Rate Card Datasets (`v1.0`, `v1.1`...) | P1 | Commercial Director | Ready | `backlog/ready/AB-1051-versioned-rate-cards.md` |
| `AB#1052` | Blended Rate Cards, Supplier Cost vs. Sell Rate & Margin Sandbox | P1 | Commercial Director | Ready | `backlog/ready/AB-1052-blended-rates-margin.md` |
| `AB#1053` | Commercial Model Toggle (`T&M` vs. `Fixed Price` Risk & Margin) | P1 | Bid Lead | Ready | `backlog/ready/AB-1053-tm-vs-fixed-price.md` |
| `AB#1054` | Structured GovTech RACI Matrix + Rule & AI Sidecar Auditor | P2 | Assurance Lead | Ready | `backlog/ready/AB-1054-raci-matrix-sidecar.md` |
| `AB#1055` | CSV & Markdown Bid Proposal Export (with Version, Margin & RACI) | P2 | Bid Lead | Idea | `backlog/ideas/AB-1055-bid-proposal-export.md` |
| `AB#1056` | Multi-Year Compound Indexation Uplift (`Year 1–3`) | P2 | Commercial Director | Idea | `backlog/ideas/AB-1056-multi-year-indexation.md` |
| `AB#1057` | Estimate Audit Trail & Change History | P2 | GovTech Assurance | Idea | `backlog/ideas/AB-1057-estimate-audit-trail.md` |
| `AB#1058` | Side-by-Side Bid Option Comparison (`/compare`) | P3 | Bid Lead | Idea | `backlog/ideas/AB-1058-bid-comparison.md` |
| `AB#1059` | Azure DevOps / Jira MCP Live Backlog Sync | P3 | Engineering Enablement | Idea | `backlog/ideas/AB-1059-ado-mcp-integration.md` |



