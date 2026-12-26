# AB-1069 Review Pack: Production Data-Safety EF Core Migration Guardrails

## 1. Specification Delta
```diff
diff --git a/specs/requirements.md b/specs/requirements.md
index a0a519d..97a1058 100644
--- a/specs/requirements.md
+++ b/specs/requirements.md
@@ -52,6 +52,11 @@
 - **Resilience**: `AddApplication()` and `AddInfrastructure()` extensions; `CancellationToken` thread-through; Global `IExceptionHandler` mapping `DomainException` to RFC 7807 `ProblemDetails`.
 - **RBAC Enforcement**: Angular `HttpInterceptor` propagates `X-Active-Persona` header; API enforces role-based policy on write/delete operations.
 
+### Database Migrations & Data Safety (AB#1069)
+- **Destructive Actions Gate**: CI/CD unit test enforces explicit `[AllowDestructiveMigration]` justification comments for `DropTable`/`DropColumn`/`TRUNCATE`/`DELETE FROM` in any migration created after initial release.
+- **Deletion Protection**: Unit tests prevent `EnsureDeleted()` usage in `Infrastructure` or `Api` projects.
+- **Idempotent Migration**: Startup `MigrateAsync()` gated via `Database:AutoMigrateOnStartup` configuration.
+
 ### Resolved Decisions
 1. Discount application order (contingency vs discount): Contingency is applied to Subtotal FIRST, and Discount is applied to (Subtotal + Contingency) SECOND, before UK VAT (20%).
```

## 2. Architectural & Blast-Radius Impact
```
 src/Pricing.Api/Program.cs                         |  4 ++
 src/Pricing.Api/appsettings.Development.json       |  3 ++
 src/Pricing.Api/appsettings.json                   |  5 +-
 .../Migrations/20261225102413_AddPersonas.cs       |  1 +
 .../Migrations/20261225161111_AddLookupsAndSeed.cs |  2 +
 tests/Pricing.Tests/MigrationSafetyTests.cs        | 59 ++++++++++++++++++++++
 6 files changed, 73 insertions(+), 1 deletion(-)
```
Untouched projects: `Pricing.Domain`, `Pricing.Application`, `Pricing.Client`.

## 3. Per-Project Breakdown
- **Pricing.Api**: Configured `Program.cs` to gate `MigrateAsync()` using `Database:AutoMigrateOnStartup` setting; updated `appsettings.json` (prod, `false`) and `appsettings.Development.json` (`true`).
- **Pricing.Infrastructure**: Annotated existing destructive migrations with `// [AllowDestructiveMigration]` to satisfy safety guardrails.
- **Pricing.Tests**: Implemented `MigrationSafetyTests.cs` to enforce destructive action justification and prohibit `EnsureDeleted()` calls.

## 4. Standards Compliance Audit
- **NET-06**: [PASS] EF Core migrations now gated by configuration, ensuring safe startup behavior.
- **SEC-02**: [PASS] No unsafe SQL patterns introduced; tests enforce boundary protection.
- **dotnet test**: [PASS] 22/22 tests passed.
- **dotnet build**: [PASS] 0 Warnings, 0 Errors.

## 5. Visual Before & After
N/A (Backend / Infrastructure changes only)

## 6. Live Verification & Human Sign-Off Checklist
- [ ] Run `dotnet test` and confirm 22 tests pass.
- [ ] Confirm `appsettings.Development.json` has `"AutoMigrateOnStartup": true`.
- [ ] Confirm `appsettings.json` has `"AutoMigrateOnStartup": false`.
- [ ] Verify `AddPersonas.cs` contains `// [AllowDestructiveMigration]` before `DropTable`.
- [ ] Human Sign-Off: ____________________
