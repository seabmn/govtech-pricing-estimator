## Functional Requirements

### Role Day-Rates
- Junior Dev: £450
- Senior Dev: £650
- Principal Architect: £850
- Delivery Lead: £750

### Workstream Assignment
- Drag-and-drop allocation across workstreams
- Real-time cost recalculations

### Contingency & Discounts
- Default 15% contingency
- Custom discount percentages
- UK VAT (20%) applied post-discount

### Multilingual Interface (i18n - AB#1042)
- Supported Locales: English (`en-GB`), Welsh (`cy-GB`), Scottish Gaelic (`gd-GB`). Default: `en-GB`.
- Language Switcher & Persistence: Keyboard-accessible control in UI; selection persists in `localStorage`.
- Complete Visible & Accessible Localization: All headings, labels, buttons, workstreams, roles, summary items, and non-visible accessibility attributes (`<html lang>`, `aria-label`) dynamically update.
- Currency Invariant: All monetary values remain formatted in GBP (`£`).

### Mobile Responsive Layout & Touch Assignment (AB#1043)
- **Responsive Reflow (`320px`–`767px`)**: Collapse three-column desktop grid into a single-column stacked layout on mobile with zero horizontal overflow (`scrollWidth <= innerWidth`).
- **Touch-Friendly Role Assignment**: Provide an accessible mobile/touch assignment flow (selecting a target workstream and tapping `+ Add` on any role card, plus moving or removing rows) without relying on pointer drag-and-drop, while keeping drag-and-drop active on desktop (`>= 768px`).
- **Localized Controls**: All mobile controls, workstream selectors, and action buttons support `en-GB`, `cy-GB`, and `gd-GB`.

### SQL Server Seeded Reference Data & REST Lookup Endpoints (AB#1044)
- **Persisted Lookup Entities (`UI-10`)**: `RoleRateEntity` (Junior Dev £450, Senior Dev £650, Principal Architect £850, Delivery Lead £750) and `WorkstreamEntity` (Discovery, Alpha, Beta, Live with sort order) persisted in SQL Server 2025 via EF Core entities and migrations.
- **Idempotent Startup Seeding**: Database seeder automatically applies migrations and seeds lookup reference data plus 2 realistic sample GovTech estimates if `Estimates` table is empty.
- **REST Endpoints (`Pricing.Api`)**: Exposes `GET /api/roles` and `GET /api/workstreams` from SQL Server.
- **Zero Hardcoded Frontend Lookups**: Angular SPA fetches roles and workstreams via `HttpClient` (`GET /api/roles`, `GET /api/workstreams`), eliminating hardcoded lookup arrays.

### Resolved Decisions
1. Discount application order (contingency vs discount): Contingency is applied to Subtotal FIRST, and Discount is applied to (Subtotal + Contingency) SECOND, before UK VAT (20%).

### Open Questions
1. Multi-year indexation formulas
2. Blended rate calculation for mixed roles
3. Part-day allocation handling
4. Currency conversion support
5. Team rate vs individual rate prioritization
6. Milestone-based billing models
7. Escalation thresholds for contingency
8. Historical data benchmarking
9. Regulatory compliance tracking