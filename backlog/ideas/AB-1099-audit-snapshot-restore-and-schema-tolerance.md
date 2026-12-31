# AB#1099 — Point-in-Time Audit Snapshot Restore, Field-Level Diffs & Legacy Schema Tolerance
- **Priority**: P2 | **Sponsor**: Product Owner & GovTech Assurance | **Status**: Idea
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`
## Requirements
1. Persist a JSON state snapshot (`SnapshotJson`) on every `AuditEntry` alongside structured field-level change summaries (`Before -> After` for Title, Discount %, Contingency %, Commercial Model, and added/removed/updated role allocations).
2. On `/estimates` Audit History, allow users to inspect the exact diff of any version and click **"Restore Point-in-Time Snapshot"** to load that historical state into `/builder` as a new editable draft.
3. Implement resilient backward-compatible deserialization when loading historical estimates or snapshots created under older schema versions (defaulting missing newer fields cleanly and displaying an informational GOV.UK inset notice rather than failing).
