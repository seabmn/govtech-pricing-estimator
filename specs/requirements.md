## Functional Requirements

### Role Day-Rates
- Junior Dev: Â£450
- Senior Dev: Â£650
- Principal Architect: Â£850
- Delivery Lead: Â£750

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
- Currency Invariant: All monetary values remain formatted in GBP (`Â£`).

### Mobile Responsive Layout & Touch Assignment (AB#1043)
- **Responsive Reflow (`320px`â€“`767px`)**: Collapse three-column desktop grid into a single-column stacked layout on mobile with zero horizontal overflow (`scrollWidth <= innerWidth`).
- **Touch-Friendly Role Assignment**: Provide an accessible mobile/touch assignment flow (selecting a target workstream and tapping `+ Add` on any role card, plus moving or removing rows) without relying on pointer drag-and-drop, while keeping drag-and-drop active on desktop (`>= 768px`).
- **Localized Controls**: All mobile controls, workstream selectors, and action buttons support `en-GB`, `cy-GB`, and `gd-GB`.

### SQL Server Seeded Reference Data & REST Lookup Endpoints (AB#1044)
- **Persisted Lookup Entities (`UI-10`)**: `RoleRateEntity` (Junior Dev Â£450, Senior Dev Â£650, Principal Architect Â£850, Delivery Lead Â£750) and `WorkstreamEntity` (Discovery, Alpha, Beta, Live with sort order) persisted in SQL Server 2025 via EF Core entities and migrations.
- **Idempotent Startup Seeding**: Database seeder automatically applies migrations and seeds lookup reference data plus 2 realistic sample GovTech estimates if `Estimates` table is empty.
- **REST Endpoints (`Pricing.Api`)**: Exposes `GET /api/roles` and `GET /api/workstreams` from SQL Server.
- **Zero Hardcoded Frontend Lookups**: Angular SPA fetches roles and workstreams via `HttpClient` (`GET /api/roles`, `GET /api/workstreams`), eliminating hardcoded lookup arrays.

### Multi-Page Navigation & GDS / GOV.UK Service Branding (AB#1045)
- **Authentic GDS Chrome (`UI-09`)**: Crown-style `#0B0C0C` header bar with service title, `BETA` phase banner, primary navigation bar with `aria-current="page"` on active routes, and public-sector Open Government Licence footer.
- **Multi-Page Angular Routing (`app.routes.ts`)**:
  - `/builder` (**Estimate Builder**): Role Palette, Role-Based Permissions, Drag-and-Drop / Touch Workstream Board, and Live Cost Summary.
  - `/estimates` (**Saved Estimates Register**): Full-page searchable/filterable table of saved SQL Server estimates with Gross Total, Creation Date, Load into Builder action, and Delete action (role-gated).
  - `/rate-card` (**SFIA Day-Rate Card**): Read-only reference table of all SQL Server day rates (`GET /api/roles`) with localized role descriptions and SFIA levels (role-gated day rate editing for Commercial Director).
- **Complete Localization & Accessibility**: All page headings, navigation links, filters, tables, and ARIA attributes fully localized across `en-GB`, `cy-GB`, and `gd-GB`. Zero `@axe-core/playwright` accessibility violations across all routes and viewports (`1280x800` and `375x812`).

### Active User Role Selector & Role-Based Permissions (AB#1046)
- **SQL Server-Backed Personas (`GET /api/personas`)**: Returns 3 government user roles (`BidViewer`, `DeliveryManager`, `CommercialDirector`) with explicit permission definitions (`Bid Reviewer`, `Delivery Manager`, `Commercial Director`).
- **Active Role Selector**: Accessible dropdown in GDS header/phase banner (persisted to `localStorage`, localized in `en-GB`, `cy-GB`, `gd-GB`).
- **Permission Enforcement**: Dynamically restricts UI actions (Saving, Deleting, Discount % caps up to 10% for Delivery Manager, Day-rate editing) based on active persona, displaying clear GDS notification banners for role restrictions.
- **Verification & Accessibility**: Playwright E2E tests verifying role switching and permission enforcement with zero `@axe-core/playwright` violations.

### Enterprise Architectural Hardening (AB#1050)
- **Zero EF Core in Controllers**: API Controllers delegate to Application Services (`IRoleService`, `IWorkstreamService`, `IPersonaService`).
- **Domain Invariants**: Core business logic encapsulated in Domain models with `DomainException` handling.
- **Resilience**: `AddApplication()` and `AddInfrastructure()` extensions; `CancellationToken` thread-through; Global `IExceptionHandler` mapping `DomainException` to RFC 7807 `ProblemDetails`.
- **RBAC Enforcement**: Angular `HttpInterceptor` propagates `X-Active-Persona` header; API enforces role-based policy on write/delete operations.

### Database Migrations & Data Safety (AB#1069)
- **Destructive Actions Gate**: CI/CD unit test enforces explicit `[AllowDestructiveMigration]` justification comments for `DropTable`/`DropColumn`/`TRUNCATE`/`DELETE FROM` in any migration created after initial release.
- **Deletion Protection**: Unit tests prevent `EnsureDeleted()` usage in `Infrastructure` or `Api` projects.
- **Idempotent Migration**: Startup `MigrateAsync()` gated via `Database:AutoMigrateOnStartup` configuration.

### Production Cross-Cutting Foundation & Compliance Audit Trail (AB-1061)
- **Observability & Health**: OpenTelemetry tracing and metrics configured with service name `Pricing.Api`, plus `/health/live` and `/health/ready` endpoints checking `EstimatorDbContext`.
- **Resilience & Concurrency**: SQL Server `EnableRetryOnFailure` and `[Timestamp] byte[] RowVersion` optimistic concurrency on `Estimate` mapped to `409 Conflict` `ProblemDetails`.
- **Edge Security & Rate Limiting**: ASP.NET Core `AddRateLimiter` and security headers middleware (`X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`).
- **Transactional Compliance Audit Ledger**: EF Core `SaveChangesInterceptor` (`AuditInterceptor`) capturing `Added`, `Modified`, and `Deleted` events for `Estimate` inside the transaction, exposed via `GET /api/estimates/{id}/audit`.
- **Angular Audit History & Localization**: Saved Estimates register displays Audit action button; clicking opens Audit History panel with populated `govuk-table` or localized (`en-GB`, `cy-GB`, `gd-GB`) empty-state inset notice.
- **Playwright E2E Verification**: Dedicated Playwright test `src/client/e2e/ab-1061-audit-trail.spec.ts` verifying both empty state and populated state audit UI interactions.

### Accessible Notification Banner Dismissal & Auto-Clearing (AB-1087)
- **WCAG 2.2 SC 2.2.1 Compliance**: No 5-second auto-dismiss timers on notification banners; banners remain visible until explicitly dismissed or cleared by navigation/actions.
- **Manual Dismiss Button**: Accessible, localized (`en-GB`, `cy-GB`, `gd-GB`) Dismiss button inside `NotificationComponent` that clears the banner immediately on click.
- **Route Navigation Clearing**: Angular `Router.events` (`NavigationEnd`) automatically clears any active notification banner when navigating between `/builder`, `/estimates`, and `/rate-card`.
- **Action Clearing**: Automatically clears prior `success` banners when clicking **New Estimate** or mutating allocations/discounts, while error banners persist until explicitly dismissed.
- **E2E & Accessibility Gate**: Verified via Playwright E2E (`src/client/e2e/ab-1087-notification-dismiss.spec.ts`) across all 3 outcomes (valid dismissal, route-navigation clear, and error banner persistence) with zero `@axe-core/playwright` violations.

### GDS Button Progress Cues, Double-Click Protection & Configurable HTTP Timeout Interceptor (AB#1090)
- **Active Button Progress Cues & Double-Click Protection**: Save Estimate button displays `data-prevent-double-click=\"true\"`, disables when in-flight, shows localized "Savingâ€¦" text, prevents duplicate HTTP requests during submission, and displays success notification with timestamp (`Estimate saved at HH:mm:ss`).
- **Configurable HTTP Timeout Interceptor**: Default 10-second (10000ms) HTTP timeout via RxJS timeout operator and HttpInterceptorFn, aborting timed-out requests cleanly, re-enabling buttons, and showing localized GOV.UK timeout error banners.
- **Request Timeout Override**: Allows long-running requests to override the default 10-second timeout via `HttpContextToken` (`REQUEST_TIMEOUT_MS`).
- **3-Outcome Behavioral Coverage & Accessibility**: Comprehensive test coverage across valid success, warning/empty state, and error/timeout states, with zero `@axe-core/playwright` accessibility violations.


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
