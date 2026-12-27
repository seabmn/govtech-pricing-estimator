# 04 — Evidence & Visual Walkthrough Showcase

Every completed story produces an auditable dossier stored in `specs/archive/reviews/` (or active `specs/reviews/`), linking requirements, `git diff --stat`, test pass counts, and visual proof.

## Key Milestones & Review Packs
- **[AB#1048 — Official GOV.UK Design System (`govuk-frontend`)](../../specs/archive/reviews/AB-1048-review-pack.md)**: Transition from custom styling to full GDS service chrome, 3-column builder, and 2×2 workstream grid (`AB-1048-before.png` → `AB-1048-after.png`).
- **[AB#1050 — Clean Architecture, ProblemDetails & RBAC](../../specs/archive/reviews/AB-1050-review-pack.md)**: Server-side persona policy enforcement (`CommercialDirector`, `DeliveryManager`, `BidViewer`) and RFC 7807 error responses.
- **[AB#1051 — Versioned & Immutable Rate Cards](../../specs/archive/reviews/AB-1051-review-pack.md)**: Multi-layer SQL Server 2025 migration (`AddVersionedRateCards`), `409 Conflict` immutability lock caught and self-healed by `@code-reviewer`, and localized `v1.0` badges.
- **[AB#1060 — Accessible GOV.UK Notification Banners](../../specs/archive/reviews/AB-1060-review-pack.md)**: Replaced blocking `window.alert()` dialogs using Signal reactivity and Hypothesis-Driven Debugging.
- **[AB#1064 / AB#1068 / AB#1069 — Automated Quality, Architecture & Migration Safety Gates](../../specs/archive/reviews/AB-1069-review-pack.md)**: Zero-server SonarAnalyzer, NetArchTest, and non-destructive migration enforcement.
