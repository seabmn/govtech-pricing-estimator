# Weekly Prioritized Demo & Conflict-Safe Batch Plan

All stories in `backlog/ready/` and `backlog/defects/` have pre-approved GovTech defaults (zero open SME questions):
- **Target Gross Margin Threshold**: `25.00%` | **Minimum Fixed Price Contingency**: `15.00%` | **UK VAT**: `20.00%`
- **Default Annual Indexation Uplift**: `5.00%` | **Framework Volume Rebates**: `2.00%` (> £100k net), `4.00%` (> £250k net)
- **Client Portal Link Expiry**: `7 days` | **Executive Approval Threshold**: `> £100,000.00` net or `< 25.00%` margin

## Ordered Execution Batches (Merge & Run `scripts/cleanup-merged.ps1` Between Batches)
1. **Batch A2 (Immediate Stabilization & Wave 1 Completion — P1)**:
   - `AB-1088` (Fix `409 Conflict` on re-saving Draft estimates against `v1.0` + `.NET` real-seed & E2E regression tests)
   - `AB-1087` (Fix 5-second auto-dismiss timer & route-change clearing in `NotificationService` + E2E timer test)
   - `AB-1063` (Complete Phases, Schedules & UK Working-Day Milestones)
2. **Batch B (CI Portability & Coverage Proof — P1)**: `AB-1085` (WebApplicationFactory + FsCheck + SQLite CI), `AB-1086` (Clickable HTML + ADO Coverage)
3. **Batch C (Boss Demo "Wow" Pack — P1, Zero Calculator Overlap)**: `AB-1055` (Role-Redacted Export), `AB-1058` (`/compare`), `AB-1084` (In-App AI Bid Co-Pilot Sidecar)
4. **Batch D (Governance & Copilot Studio — P1)**: `AB-1076` (Approval Workflow), `AB-1077` (`/assure` Scorecard), `AB-1062` (MCP Server)
5. **Batch E (Enterprise Azure & Security — P1)**: `AB-1074` (Entra ID Auth), `AB-1075` (Azure Bicep IaC), `AB-1073` (Clone & Bid Lock)
6. **Batch F (Pricing Math Extensions — Run Sequentially, Merge Each Before Next)**: `AB-1056` -> `AB-1070` -> `AB-1072`
7. **Batch G (Commercial Polish — P2/P3)**: `AB-1071`, `AB-1079`, `AB-1080`, `AB-1078`, `AB-1081`, `AB-1082`, `AB-1083`
   - AB-1089 (Localize notification banner titles/messages across en-GB/cy-GB/gd-GB + zero-token key-parity test)
   - AB-1090 (GDS button progress cues, double-click prevention, timestamped save banners & 10s extendable HTTP timeout interceptor)
   - AB-1052 (Fix DbInitializer seeding + restore emoveAllocation / oles() in PricingStateService + capture screenshots)
   - AB-1053 (Fix missing Fixed Price totals/Save button + add ANG-08 E2E numeric recalculation tests for SC/DV & Legacy risk factors)
   - AB-1061 (Record Created in AuditInterceptor, render populated + empty-state Audit UI on /estimates, set Pricing.Api OTel name, and add ANG-10 Audit button E2E tests)

