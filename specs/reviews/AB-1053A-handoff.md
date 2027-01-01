# Automated Handoff & Diagnostic Snapshot - AB-1053A
- **Timestamp (UTC):** 2027-01-01T11:36:03.5351758Z
- **Queue Status:** ESCALATED
- **Reason / Gate Failure:** story_timeout

## Working Tree Status (git status -s)
```text
M src/Pricing.Api/Controllers/EstimatesController.cs
 M src/Pricing.Api/appsettings.Development.json
 M src/Pricing.Api/appsettings.json
 M src/Pricing.Application/CreateEstimateDto.cs
 M src/Pricing.Application/EstimateDataModel.cs
 M src/Pricing.Application/EstimateDto.cs
 M src/Pricing.Application/EstimateService.cs
 M src/Pricing.Application/UpdateEstimateDto.cs
 M src/Pricing.Domain/EstimateBreakdown.cs
 M src/Pricing.Domain/PricingCalculator.cs
 M src/Pricing.Domain/WorkstreamAllocation.cs
 M src/Pricing.Infrastructure/DesignTimeEstimatorDbContextFactory.cs
 M src/Pricing.Infrastructure/Estimate.cs
 M src/Pricing.Infrastructure/EstimatorDbContext.cs
 M src/Pricing.Infrastructure/SqlEstimateRepository.cs
?? src/Pricing.Domain/CommercialModel.cs
```

## Last 35 Lines of Execution Log
```text
at Microsoft.EntityFrameworkCore.Storage.RelationalCommand.ExecuteReaderAsync(RelationalCommandParameterObject parameterObject, CancellationToken cancellationToken)
   at Microsoft.EntityFrameworkCore.Storage.RelationalCommand.ExecuteReaderAsync(RelationalCommandParameterObject parameterObject, CancellationToken cancellationToken)
   at Microsoft.EntityFrameworkCore.Query.Internal.SingleQueryingEnumerable`1.AsyncEnumerator.InitializeReaderAsync(AsyncEnumerator enumerator, CancellationToken cancellationToken)
   at Microsoft.EntityFrameworkCore.Storage.ExecutionStrategy.<>c__DisplayClass30_0`2.<<ExecuteAsync>b__0>d.MoveNext()
--- End of stack trace from previous location ---
   at Microsoft.EntityFrameworkCore.Storage.ExecutionStrategy.ExecuteImplementationAsync[TState,TResult](Func`4 operation, Func`4 verifySucceeded, TState state, CancellationToken cancellationToken)
   at Microsoft.EntityFrameworkCore.Storage.ExecutionStrategy.ExecuteImplementationAsync[TState,TResult](Func`4 operation, Func`4 verifySucceeded, TState state, CancellationToken cancellationToken)
   at Microsoft.EntityFrameworkCore.Storage.ExecutionStrategy.ExecuteAsync[TState,TResult](TState state, Func`4 operation, Func`4 verifySucceeded, CancellationToken cancellationToken)
   at Microsoft.EntityFrameworkCore.Query.Internal.SingleQueryingEnumerable`1.AsyncEnumerator.MoveNextAsync()
   at Microsoft.EntityFrameworkCore.EntityFrameworkQueryableExtensions.ToListAsync[TSource](IQueryable`1 source, CancellationToken cancellationToken)
   at Microsoft.EntityFrameworkCore.EntityFrameworkQueryableExtensions.ToListAsync[TSource](IQueryable`1 source, CancellationToken cancellationToken)
   at Pricing.Infrastructure.DbInitializer.SeedAsync(EstimatorDbContext context, CancellationToken cancellationToken) in E:\dev\worktrees\AB-1053A\src\Pricing.Infrastructure\DbInitializer.cs:line 93
   at Program.<Main>$(String[] args) in E:\dev\worktrees\AB-1053A\src\Pricing.Api\Program.cs:line 76
   at Program.<Main>(String[] args)
   at InvokeStub_Program.<Main>(Object, Span`1)
   at System.Reflection.MethodBaseInvoker.InvokeWithOneArg(Object obj, BindingFlags invokeAttr, Binder binder, Object[] parameters, CultureInfo culture)
--- End of stack trace from previous location ---
   at Microsoft.AspNetCore.Mvc.Testing.DeferredHostBuilder.DeferredHost.StartAsync(CancellationToken cancellationToken)
   at Microsoft.Extensions.Hosting.HostingAbstractionsHostExtensions.Start(IHost host)
   at Microsoft.AspNetCore.Mvc.Testing.WebApplicationFactory`1.CreateHost(IHostBuilder builder)
   at Microsoft.AspNetCore.Mvc.Testing.WebApplicationFactory`1.ConfigureHostBuilder(IHostBuilder hostBuilder)
   at Microsoft.AspNetCore.Mvc.Testing.WebApplicationFactory`1.StartServer()
   at Microsoft.AspNetCore.Mvc.Testing.WebApplicationFactory`1.CreateDefaultClient(DelegatingHandler[] handlers)
   at Microsoft.AspNetCore.Mvc.Testing.WebApplicationFactory`1.CreateDefaultClient(Uri baseAddress, DelegatingHandler[] handlers)
   at Microsoft.AspNetCore.Mvc.Testing.WebApplicationFactory`1.CreateClient(WebApplicationFactoryClientOptions options)
   at Microsoft.AspNetCore.Mvc.Testing.WebApplicationFactory`1.CreateClient()
   at Pricing.Tests.EstimatesApiIntegrationTests.PreviewEstimate_ReturnsBreakdown() in E:\dev\worktrees\AB-1053A\tests\Pricing.Tests\EstimateServiceTests.cs:line 212
--- End of stack trace from previous location ---

Failed!  - Failed:     7, Passed:    25, Skipped:     0, Total:    32, Duration: 2 s - Pricing.Tests.dll (net10.0)
[0m
[0mâ†’ [0mRead tests/Pricing.Tests/ArchitectureTests.cs
[0mâœ± [0mGrep "EstimatesApiIntegrationTests"[90m 2 matches[0m
[0mâ†’ [0mRead tests/Pricing.Tests/EstimateServiceTests.cs[90m [limit=150, offset=170][0m
[0mâ†’ [0mRead scripts/reset-dev-db.ps1
```