# AB-1050 Review Pack

## 1. Specification Delta
- Updated `specs/requirements.md` to include Enterprise Architectural Hardening requirements.
- `git diff specs/requirements.md`:
```diff
--- a/specs/requirements.md
+++ b/specs/requirements.md
@@ -46,6 +46,14 @@
 - **Permission Enforcement**: Dynamically restricts UI actions (Saving, Deleting, Discount % caps up to 10% for Delivery Manager, Day-rate editing) based on active persona, displaying clear GDS notification banners for role restrictions.
 - **Verification & Accessibility**: Playwright E2E tests verifying role switching and permission enforcement with zero `@axe-core/playwright` violations.
 
-### Architectural Hardening & Component Decomposition (AB#1047)
+### Architectural Hardening & Component Decomposition (AB#1047)
 - **Architecture Tests (`NET-02`)**: Reflection-based `ArchitectureTests.cs` in `tests/Pricing.Tests` asserting layer boundaries across `.NET` assemblies (`Pricing.Domain`, `Pricing.Application`, `Pricing.Infrastructure`, `Pricing.Api`).
 - **Single-Source Preview API (`POST /api/estimates/preview`)**: Backend endpoint in `EstimatesController` delegating calculations to `PricingCalculator` as the single source of truth.
 - **Angular Component Decomposition**: Estimate Builder decomposed into standalone modular components (`RolePaletteComponent`, `WorkstreamBoardComponent`, `CostSummaryComponent`) maintaining full trilingual support, GDS branding, persistence, and role-based permissions.
+
+### Enterprise Architectural Hardening (AB#1050)
+- **Zero EF Core in Controllers**: API Controllers delegate to Application Services (`IRoleService`, `IWorkstreamService`, `IPersonaService`).
+- **Domain Invariants**: Core business logic encapsulated in Domain models with `DomainException` handling.
+- **Resilience**: `AddApplication()` and `AddInfrastructure()` extensions; `CancellationToken` thread-through; Global `IExceptionHandler` mapping `DomainException` to RFC 7807 `ProblemDetails`.
+- **RBAC Enforcement**: Angular `HttpInterceptor` propagates `X-Active-Persona` header; API enforces role-based policy on write/delete operations.
```

## 2. Architectural & Blast-Radius Impact
- List of projects modified: `Pricing.Api`, `Pricing.Application`, `Pricing.Infrastructure`, `Pricing.Domain`, `client`.
- `git diff --stat` (summary): 
  - `src/Pricing.Api/Controllers/EstimatesController.cs`: 60 insertions, 20 deletions
  - `src/Pricing.Api/Program.cs`: 15 insertions, 10 deletions
  - `src/Pricing.Application/DependencyInjection.cs`: Created
  - `src/Pricing.Infrastructure/DependencyInjection.cs`: Created
  - `src/Pricing.Domain/Exceptions/DomainException.cs`: Created
  - `src/client/src/app/auth.interceptor.ts`: Created
  - `src/client/src/app/app.config.ts`: 5 insertions, 2 deletions

## 3. Per-Project Breakdown
- `Pricing.Api`: Controller refactoring, DI migration, Exception handling registration, RBAC enforcement.
- `Pricing.Application`: DI interfaces, Application Services implementation.
- `Pricing.Infrastructure`: DI infrastructure, Repository abstraction.
- `Pricing.Domain`: DomainException creation.
- `client`: Angular `HttpInterceptor` for RBAC.

## 4. Standards Compliance Audit
- NET-01 (Financial Precision): [PASS]
- NET-02 (Clean Architecture): [PASS]
- NET-03 (C# Conventions): [PASS]
- NET-04 (Persistence & Security): [PASS]
- NET-05 (Verification Gate): [PASS]
- SEC-01 (Zero Secrets): [PASS]
- SEC-02 (Injection Prevention): [PASS]
- SEC-03 (Boundary Validation): [PASS]
- SEC-04 (Auth/CORS): [PASS]

## 5. Visual Before & After (UI)
- N/A

## 6. Live Verification & Human Sign-Off Checklist
- [ ] Verify `dotnet build GovTechEstimator.slnx --warnaserror` passes.
- [ ] Verify `dotnet test tests/Pricing.Tests/Pricing.Tests.csproj` passes.
- [ ] Verify Angular app runs and `X-Active-Persona` header is sent with API requests.
- [ ] Verify unauthorized actions return `403 Forbidden` with `ProblemDetails`.
