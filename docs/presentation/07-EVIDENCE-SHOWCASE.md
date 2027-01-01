# 04 — Evidence & Visual Walkthrough Showcase

Every completed story produces an auditable dossier in `specs/archive/reviews/` (or active `specs/reviews/`), linking Gherkin requirements, verbatim `git diff --stat master`, test counts, Before/After screenshots, and curated per-scenario Playwright `.webm` clips (`specs/reviews/videos/`).

## Completed Foundation & Governance Milestones (Merged on `master`)
1. **[AB#1042 — Multilingual UK Localization (`en-GB`, `cy-GB`, `gd-GB`)](../../specs/archive/reviews/AB-1042-review-pack.md)**: Runtime switching across English, Welsh, and Scottish Gaelic with `localStorage` persistence and GBP currency formatting.
2. **[AB#1043 — Mobile-First Responsive Layout & Touch Assignment](../../specs/archive/reviews/AB-1043-review-pack.md)**: Zero horizontal overflow at `375×812` mobile viewport (`AB-1043-before.png` → `AB-1043-after.png`).
3. **[AB#1044 / AB#1049 — SQL Server 2025 Persistence & Expanded SFIA Catalog](../../specs/archive/reviews/AB-1049-review-pack.md)**: Database-seeded roles/workstreams, full Estimate CRUD persistence, and `/api` proxy wiring.
4. **[AB#1045 / AB#1048 — Official GOV.UK Design System (`govuk-frontend`)](../../specs/archive/reviews/AB-1048-review-pack.md)**: Full GDS service chrome, 3-column builder, 2×2 workstream grid, and Open Government Licence footer (`AB-1048-before.png` → `AB-1048-after.png`).
5. **[AB#1046 / AB#1050 — Clean Architecture, RFC 7807 ProblemDetails & RBAC](../../specs/archive/reviews/AB-1050-review-pack.md)**: Server-side `X-Active-Persona` enforcement (`CommercialDirector`, `DeliveryManager`, `BidViewer`) and structured error contracts.
6. **[AB#1051 — Versioned & Immutable Rate Card Datasets](../../specs/archive/reviews/AB-1051-review-pack.md)**: `RateCardVersion` entity + `AddVersionedRateCards` EF migration, `409 Conflict` immutability lock caught and self-healed by `@code-reviewer`, and localized `v1.0` badges (`AB-1051-before.png` → `AB-1051-after.png`).
7. **[AB#1060 / AB#1067 — Accessible GOV.UK Notification Banners & `UI-13` Labels](../../specs/archive/reviews/AB-1067-review-pack.md)**: Replaced `window.alert()` via Hypothesis-Driven Debugging, removed duplicate banner markup, and added visible GDS `<label>` associations (`AB-1067-before.png` → `AB-1067-after.png`).
8. **[AB#1064 / AB#1068 / AB#1069 — Automated Quality, Architecture & Migration Safety Gates](../../specs/archive/reviews/AB-1069-review-pack.md)**: `SonarAnalyzer.CSharp`, `eslint-plugin-sonarjs`, `NetArchTest.Rules`, and non-destructive EF Core migration gates (`22/22` xUnit tests green).

## Upcoming Demo Showcase Additions (As Batches A–E Merge)
- *Wave 1 Commercial Depth*: Blended internal cost vs. customer sell margin sandbox (`AB#1052`), T&M vs. Fixed Price toggle (`AB#1053`), RACI matrix sidecar (`AB#1054`), audit trail (`AB#1061`), and UK working-day phases/milestones (`AB#1063`).
- *Executive "Wow" Pack*: Role-redacted CSV/Markdown proposal export (`AB#1055`), side-by-side `/compare` view (`AB#1058`), and In-App AI Bid Co-Pilot & Omission Reviewer sidecar (`AB#1084`).
