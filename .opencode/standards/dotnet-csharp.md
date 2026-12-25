# Standard: .NET & C# Engineering Practices
- **NET-01 (Financial Precision):** Every currency amount, rate, percentage, and day count MUST use `decimal` (never `double` or `float`). Round currency outputs to 2 decimal places using `MidpointRounding.AwayFromZero`.
- **NET-02 (Clean Architecture Boundaries):** `Domain` projects MUST have zero external NuGet dependencies and zero EF Core, SQL, or HTTP references. `Application` references only `Domain`.
- **NET-03 (C# Conventions):** File-scoped namespaces (`namespace X;`), PascalCase public members, nullable reference types enabled, multi-line formatting.
- **NET-04 (Persistence & Security):** EF Core decimal columns MUST specify `[Precision(18, 2)]`. Never concatenate raw SQL strings.
- **NET-05 (Verification Gate):** Must pass `dotnet build --warnaserror` (0 warnings) and all `dotnet test` suites.
- **NET-06 (EF Core Migrations & Runtime Startup):** Any `DbContext` model change MUST include a matching EF Core migration (`dotnet ef migrations has-pending-model-changes` must exit 0) and apply cleanly via `MigrateAsync()`—never call `EnsureCreated()` alongside Migrations.
