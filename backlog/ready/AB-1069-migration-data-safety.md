# AB#1069 — Production Data-Safety EF Core Migration Guardrails
- **Priority**: P1 | **Sponsor**: Principal Architect & Live Ops | **Status**: Ready
- **Scope**: `tests/Pricing.Tests` (`ArchitectureTests.cs`) + `src/Pricing.Api` (`Program.cs`, `appsettings.json`, `appsettings.Development.json`)
## Requirements
1. Add an xUnit test scanning `src/Pricing.Infrastructure/Migrations/*.cs` (for all migrations created after `InitialCreate`) that FAILS if any migration calls `DropTable(`, `DropColumn(`, `TRUNCATE`, or `DELETE FROM` without an explicit `[AllowDestructiveMigration]` justification comment.
2. Add an xUnit test verifying `EnsureDeleted(` does NOT appear anywhere in `src/Pricing.Infrastructure` or `src/Pricing.Api`.
3. Gate `db.Database.MigrateAsync()` in `Program.cs` behind `Database:AutoMigrateOnStartup` (`true` in `appsettings.Development.json`, `false` in `appsettings.json` for Azure App Service CI/CD idempotent SQL releases).
4. Verify `dotnet build GovTechEstimator.slnx --warnaserror` and `dotnet test` pass 100%, and write `specs/reviews/AB-1069-review-pack.md`.

