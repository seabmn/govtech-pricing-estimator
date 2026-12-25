# Change Request: AB#1049 — Fix Save Estimate Proxy (404) & Expand SFIA Role Catalog
- **Work Item**: Azure DevOps Story `AB#1049`
- **Scope**: `src/Pricing.Infrastructure` + `src/Pricing.Api` + `src/client` + `tests/Pricing.Tests`
## Requirements
1. Fix the `404 Not Found` error when Angular calls `/api/estimates` (and `/api/roles`, `/api/workstreams`, `/api/personas`, `/api/estimates/preview`) from `http://localhost:4200` by adding `src/client/proxy.conf.json` forwarding `/api` to `Pricing.Api`'s HTTP port (`launchSettings.json`) and wiring `"proxyConfig": "proxy.conf.json"` into `src/client/angular.json` `serve` options.
2. Expand seeded `RoleRates` in SQL Server 2025 (`DbInitializer` + `RoleRates.cs`) to include realistic GovTech roles:
   - Junior Dev (£450/day)
   - Senior Dev (£650/day)
   - Principal Architect (£850/day)
   - Delivery / Project Manager (£750/day)
   - UX Designer (£600/day)
   - QA Tester (£500/day)
   - Business Analyst (£575/day)
3. Verify saving, reloading, and deleting an estimate works end-to-end against SQL Server 2025 via Playwright E2E and xUnit tests, and generate `specs/reviews/AB-1049-review-pack.md`.
