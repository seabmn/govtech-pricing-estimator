# AB#1050 — Enterprise Architectural Hardening (Clean Seams & Server-Side RBAC)
- **Priority**: P1 | **Sponsor**: Principal Architect | **Status**: Ready
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`
## Architectural Requirements
1. **Remove EF Core from Controllers**: Refactor `RolesController`, `WorkstreamsController`, and `PersonasController` to delegate to `Pricing.Application` query/command services (`IRoleService`, `IWorkstreamService`, `IPersonaService`). Enforce via `ArchitectureTests.cs` that `Pricing.Api` has zero direct reference to `Microsoft.EntityFrameworkCore`.
2. **Rich Domain Models & Invariants**: Move core business invariants (`Estimate`, `RateCardVersion`) into `Pricing.Domain` throwing typed `DomainException`s on invalid operations.
3. **Modular DI & Cross-Cutting Resilience**: Introduce `AddApplication()` and `AddInfrastructure()` extension methods, thread `CancellationToken` through all async repository/service/controller signatures, and register a global `IExceptionHandler` mapping `DomainException` to RFC 7807 `ProblemDetails` (`400`/`403`/`409`).
4. **Server-Side Persona Enforcement**: Add an Angular `HttpInterceptor` sending `X-Active-Persona` on API requests and enforce role authorization policies on write/delete endpoints in `Pricing.Api`.
## Acceptance Criteria
- `ArchitectureTests.cs` enforces zero EF Core usage in `Pricing.Api` and zero outer references in `Pricing.Domain`.
- Unauthorized API calls (e.g., `BidViewer` calling `POST` or `DELETE /api/estimates`) return `403 Forbidden` with `ProblemDetails`.
- All `.NET` and Playwright + `axe-core` tests pass with 0 warnings.

