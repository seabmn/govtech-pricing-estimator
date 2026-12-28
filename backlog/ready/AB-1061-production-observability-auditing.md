# AB#1061 — Production Cross-Cutting Foundation & Compliance Audit Trail
- **Priority**: P1 | **Sponsor**: Principal Architect & GovTech Assurance | **Status**: Ready
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`
## Requirements
1. **Observability & Health**: Configure OpenTelemetry tracing/metrics in `Pricing.Api` (Console/OTLP locally, Azure Monitor ready when `APPLICATIONINSIGHTS_CONNECTION_STRING` is set) plus `/health/live` and `/health/ready` (checking `EstimatorDbContext`).
2. **Resilience & Optimistic Concurrency**: Add `EnableRetryOnFailure` on SQL Server EF Core configuration and `[Timestamp] byte[] RowVersion` optimistic concurrency on `Estimate` (mapping `DbUpdateConcurrencyException` to `409 Conflict` `ProblemDetails`).
3. **Edge Security & Rate Limiting**: Add ASP.NET Core `AddRateLimiter` and security headers middleware (`X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`).
4. **Transactional Compliance Audit Ledger**: Persist append-only `AuditEntry` records (`EstimateId`, `ActorPersona`, `Action`, `BeforeGrossTotal`, `AfterGrossTotal`, `Summary`, `TimestampUtc`, `CorrelationId`) via EF Core `SaveChangesInterceptor` inside the same DB transaction, expose `GET /api/estimates/{id}/audit`, and display an accessible GOV.UK Audit History table in the UI.

## Remediation Note (From Live Review — Do Not Merge Until Fixed)
1. **Record `Created` Events in `AuditInterceptor`**: Ensure `AuditInterceptor` captures `EntityState.Added` (in addition to `Modified` and `Deleted`) when an `Estimate` is saved so `GET /api/estimates/{id}/audit` immediately returns a `Created` entry rather than `[]`.
2. **Render Both Populated Audit Table AND Empty-State Panel in `estimates.html` (`image_Lf-cR_.png`)**:
   - Track `selectedAuditEstimateTitle` in `EstimatesComponent` whenever **Audit** is clicked so the panel always opens visibly on screen (never silent on click).
   - When `auditEntries().length > 0`, render a `govuk-table` showing **Timestamp (UTC)**, **Persona**, **Action**, and **Changed Fields**.
   - When `auditEntries().length === 0`, render a `govuk-inset-text` empty-state notice (*"No audit entries recorded for this estimate yet."*) localized in `en-GB`, `cy-GB`, and `gd-GB`.
3. **OpenTelemetry Service Name**: Configure `.ConfigureResource(r => r.AddService("Pricing.Api"))` in `Program.cs` so metrics/traces report `service.name: Pricing.Api` instead of `unknown_service:Pricing.Api`.
4. **Playwright E2E Button Click Tests (`ANG-10`)**: Add `src/client/e2e/ab-1061-audit-trail.spec.ts` verifying both:
   - **Empty state**: Clicking **Audit** on an estimate with `[]` renders the visible *"No audit entries recorded"* inset message.
   - **Populated state**: Saving a new estimate -> navigating to `/estimates` -> clicking **Audit** renders the visible `govuk-table` containing the `Created` entry and active persona.

## First-Pass Verification Artifacts (AB-1061)
- **E2E Spec**: `src/client/e2e/ab-1061-walkthrough.spec.ts` (run via `npx playwright test e2e/ab-1061-walkthrough.spec.ts` only; include `data-testid="e2e-caption"` step overlays with 800ms holds).
- **Screenshots**: `specs/reviews/assets/AB-1061-before.png` and `specs/reviews/assets/AB-1061-after.png`.
- **Video**: `specs/reviews/videos/ab-1061.webm` (single self-contained walkthrough video for AB-1061 only).
- **Review Pack**: `specs/reviews/AB-1061-review-pack.md` containing `git diff --stat master`, 3-Outcome test proof, and working relative links to all 3 media artifacts.
