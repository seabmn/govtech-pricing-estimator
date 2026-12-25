# Change Request: AB#1046 — Active User Role Selector & Role-Based Permissions
- **Work Item**: Azure DevOps Story `AB#1046`
- **Scope**: `src/Pricing.Infrastructure` + `src/Pricing.Api` + `src/client` + `tests/Pricing.Tests`
## Requirements
1. Add a SQL Server-backed `GET /api/personas` endpoint returning 3 government user roles:
   - `BidViewer` (**Bid Reviewer** — read-only: can browse `/estimates` and `/rate-card`, can inspect estimates in `/builder`, cannot save/delete estimates or edit discounts)
   - `DeliveryManager` (**Delivery Manager** — can build, save, and edit allocations up to 10% max discount)
   - `CommercialDirector` (**Commercial Director** — full access: unrestricted discount %, delete saved estimates, and edit day rates on `/rate-card`)
2. Add an accessible **Active User Role** selector in the GDS phase banner/header (persisted to `localStorage` and localized in `en-GB`, `cy-GB`, `gd-GB`) that dynamically enforces those UI permissions and shows a clear GDS notification banner explaining any role restriction.
3. Add Playwright E2E tests verifying role switching and permission enforcement (`BidViewer` vs `CommercialDirector`), zero `axe-core` violations, and generate `specs/reviews/AB-1046-review-pack.md`.
