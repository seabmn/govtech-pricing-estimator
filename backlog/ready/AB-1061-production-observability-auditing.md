# AB#1061 — Production Cross-Cutting Foundation & Compliance Audit Trail
- **Priority**: P1 | **Sponsor**: Principal Architect & GovTech Assurance | **Status**: Ready
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`
## Requirements
1. **Observability & Health**: Configure OpenTelemetry tracing/metrics in `Pricing.Api` (Console/OTLP locally, Azure Monitor ready when `APPLICATIONINSIGHTS_CONNECTION_STRING` is set) plus `/health/live` and `/health/ready` (checking `EstimatorDbContext`).
2. **Resilience & Optimistic Concurrency**: Add `EnableRetryOnFailure` on SQL Server EF Core configuration and `[Timestamp] byte[] RowVersion` optimistic concurrency on `Estimate` (mapping `DbUpdateConcurrencyException` to `409 Conflict` `ProblemDetails`).
3. **Edge Security & Rate Limiting**: Add ASP.NET Core `AddRateLimiter` and security headers middleware (`X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`).
4. **Transactional Compliance Audit Ledger**: Persist append-only `AuditEntry` records (`EstimateId`, `ActorPersona`, `Action`, `BeforeGrossTotal`, `AfterGrossTotal`, `Summary`, `TimestampUtc`, `CorrelationId`) via EF Core `SaveChangesInterceptor` inside the same DB transaction, expose `GET /api/estimates/{id}/audit`, and display an accessible GOV.UK Audit History table in the UI.
