using System.Net;
using System.Net.Http.Json;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using Pricing.Api;
using Pricing.Application;
using Pricing.Infrastructure;

namespace Pricing.Tests;

public class SqliteTestEstimatorDbContext : EstimatorDbContext
{
    public SqliteTestEstimatorDbContext(DbContextOptions<SqliteTestEstimatorDbContext> options)
        : base(new DbContextOptionsBuilder<EstimatorDbContext>().Options)
    {
        _options = options;
    }

    private readonly DbContextOptions<SqliteTestEstimatorDbContext> _options;

    protected override void OnConfiguring(DbContextOptionsBuilder optionsBuilder)
    {
        if (!optionsBuilder.IsConfigured)
        {
            var sqliteExt = _options.FindExtension<Microsoft.EntityFrameworkCore.Sqlite.Infrastructure.Internal.SqliteOptionsExtension>();
            if (sqliteExt?.Connection != null)
            {
                optionsBuilder.UseSqlite(sqliteExt.Connection);
            }
        }
    }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);
        modelBuilder.Entity<Estimate>().Property(e => e.RowVersion).ValueGeneratedNever();
    }
}

public class CustomWebApplicationFactory : WebApplicationFactory<Program>, IAsyncLifetime
{
    private SqliteConnection? _sqliteConnection;

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        builder.UseSetting("Database:AutoMigrateOnStartup", "false");
        builder.ConfigureServices(services =>
        {
            services.RemoveAll<DbContextOptions<EstimatorDbContext>>();
            services.RemoveAll<EstimatorDbContext>();

            _sqliteConnection = new SqliteConnection("DataSource=:memory:");
            _sqliteConnection.Open();

            services.AddDbContext<SqliteTestEstimatorDbContext>((sp, options) =>
                options.UseSqlite(_sqliteConnection)
                       .AddInterceptors(sp.GetRequiredService<AuditInterceptor>()));
            services.AddScoped<EstimatorDbContext>(sp => sp.GetRequiredService<SqliteTestEstimatorDbContext>());
        });
    }

    public async Task InitializeAsync()
    {
        using var scope = Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<EstimatorDbContext>();
        await db.Database.EnsureCreatedAsync();
        await DbInitializer.SeedAsync(db);
    }

    public new async Task DisposeAsync()
    {
        if (_sqliteConnection != null)
        {
            await _sqliteConnection.DisposeAsync();
        }
        await base.DisposeAsync();
    }
}

public class ApiIntegrationTests : IClassFixture<CustomWebApplicationFactory>
{
    private readonly CustomWebApplicationFactory _factory;

    public ApiIntegrationTests(CustomWebApplicationFactory factory)
    {
        _factory = factory;
    }

    [Fact]
    public async Task BidViewer_PostEstimate_Returns403ForbiddenProblemDetails()
    {
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Add("X-Active-Persona", "BidViewer");

        var dto = new CreateEstimateDto
        {
            Title = $"Forbidden-{Guid.NewGuid()}",
            Allocations = new List<WorkstreamAllocationDto>
            {
                new() { Workstream = "Discovery", Role = "Senior Dev", Days = 5m, DayRate = 650m }
            }
        };

        var response = await client.PostAsJsonAsync("/api/estimates", dto);
        Assert.Equal(HttpStatusCode.Forbidden, response.StatusCode);
        Assert.Equal("application/problem+json", response.Content.Headers.ContentType?.MediaType);

        var problem = await response.Content.ReadFromJsonAsync<ProblemDetails>();
        Assert.NotNull(problem);
        Assert.Equal(403, problem.Status);
    }

    [Fact]
    public async Task CommercialDirector_PostEstimate_Returns201CreatedAndPersistsRecord()
    {
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Add("X-Active-Persona", "CommercialDirector");

        var title = $"Persisted-{Guid.NewGuid()}";
        var dto = new CreateEstimateDto
        {
            Title = title,
            DiscountPercent = 5m,
            ContingencyPercent = 15m,
            VatPercent = 20m,
            Allocations = new List<WorkstreamAllocationDto>
            {
                new() { Workstream = "Alpha", Role = "Principal Architect", Days = 10m, DayRate = 850m }
            }
        };

        var createResponse = await client.PostAsJsonAsync("/api/estimates", dto);
        Assert.Equal(HttpStatusCode.Created, createResponse.StatusCode);

        var created = await createResponse.Content.ReadFromJsonAsync<EstimateDto>();
        Assert.NotNull(created);
        Assert.Equal(title, created.Title);
        Assert.Equal(8500.00m, created.Subtotal);

        var getResponse = await client.GetAsync($"/api/estimates/{created.Id}");
        getResponse.EnsureSuccessStatusCode();
        var fetched = await getResponse.Content.ReadFromJsonAsync<EstimateDto>();
        Assert.NotNull(fetched);
        Assert.Equal(created.GrossTotal, fetched.GrossTotal);
    }
}
