using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Data.Sqlite;
using Microsoft.Data.SqlClient;
using System.Net;
using System.Net.Http.Json;
using Pricing.Api;
using Pricing.Application;
using Pricing.Infrastructure;
using Pricing.Domain;
using Pricing.Domain.Entities;

namespace Pricing.Tests;

public class CustomWebApplicationFactory : WebApplicationFactory<Program>
{
    private SqliteConnection? _sqliteConnection;

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        bool useSqlserver = false;
        try
        {
            var connStr = "Server=localhost;Database=GovTechEstimator_AB1085;Trusted_Connection=True;TrustServerCertificate=True";
            using var conn = new SqlConnection(connStr);
            conn.Open();
            useSqlserver = true;
        }
        catch
        {
            useSqlserver = false;
        }

        builder.UseSetting("Database:AutoMigrateOnStartup", "true");

        if (useSqlserver)
        {
            builder.UseSetting("ConnectionStrings:DefaultConnection", "Server=localhost;Database=GovTechEstimator_AB1085;Trusted_Connection=True;TrustServerCertificate=True");
            builder.UseSetting("Database:UseSqlite", "false");
        }
        else
        {
            _sqliteConnection = new SqliteConnection("DataSource=:memory:");
            _sqliteConnection.Open();
            builder.UseSetting("Database:UseSqlite", "true");
        }

        builder.ConfigureTestServices(services =>
        {
            if (!useSqlserver && _sqliteConnection != null)
            {
                var descriptor = services.SingleOrDefault(d => d.ServiceType == typeof(DbContextOptions<EstimatorDbContext>));
                if (descriptor != null)
                {
                    services.Remove(descriptor);
                }

                services.AddDbContext<EstimatorDbContext>((sp, options) =>
                {
                    options.UseSqlite(_sqliteConnection);
                    options.AddInterceptors(sp.GetRequiredService<AuditInterceptor>());
                });
            }
        });
    }

    protected override void Dispose(bool disposing)
    {
        base.Dispose(disposing);
        _sqliteConnection?.Dispose();
    }
}

public class ApiIntegrationTests : IClassFixture<CustomWebApplicationFactory>
{
    private readonly CustomWebApplicationFactory _factory;

    public ApiIntegrationTests(CustomWebApplicationFactory factory)
    {
        _factory = factory;
        EnsureSeeded();
    }

    private void EnsureSeeded()
    {
        using var scope = _factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<EstimatorDbContext>();
        if (db.Database.ProviderName?.Contains("Sqlite", StringComparison.OrdinalIgnoreCase) == true)
        {
            db.Database.EnsureCreated();
        }
        DbInitializer.SeedAsync(db).GetAwaiter().GetResult();
    }

    [Fact]
    public async Task BidViewer_PostEstimate_Returns403ForbiddenWithProblemDetails()
    {
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Add("X-Active-Persona", "BidViewer");

        var dto = new CreateEstimateDto
        {
            Title = $"BidViewer Test {Guid.NewGuid()}",
            DiscountPercent = 0m,
            Allocations = new List<WorkstreamAllocationDto>
            {
                new() { Workstream = "Discovery", Role = "Junior Dev", Days = 5m, DayRate = 450m }
            }
        };

        var response = await client.PostAsJsonAsync("/api/estimates", dto);
        var body = await response.Content.ReadAsStringAsync();

        Assert.True(response.StatusCode == HttpStatusCode.Forbidden, $"Expected 403 Forbidden, got {response.StatusCode}. Body: {body}");
        Assert.Equal("application/problem+json", response.Content.Headers.ContentType?.MediaType);
    }

    [Fact]
    public async Task CommercialDirector_PostEstimate_Returns201CreatedAndPersistsRecord()
    {
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Add("X-Active-Persona", "CommercialDirector");

        var title = $"Commercial Director Test {Guid.NewGuid()}";
        var dto = new CreateEstimateDto
        {
            Title = title,
            DiscountPercent = 5m,
            Allocations = new List<WorkstreamAllocationDto>
            {
                new() { Workstream = "Discovery", Role = "Senior Dev", Days = 10m, DayRate = 650m }
            }
        };

        var response = await client.PostAsJsonAsync("/api/estimates", dto);
        var body = await response.Content.ReadAsStringAsync();

        Assert.True(response.StatusCode == HttpStatusCode.Created, $"Expected 201 Created, got {response.StatusCode}. Body: {body}");

        var created = await response.Content.ReadFromJsonAsync<EstimateDto>();
        Assert.NotNull(created);
        Assert.Equal(title, created.Title);

        using var scope = _factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<EstimatorDbContext>();
        var persisted = await db.Estimates.Include(e => e.Allocations).FirstOrDefaultAsync(e => e.Id == created.Id);
        Assert.NotNull(persisted);
        Assert.Equal(title, persisted.Title);
        Assert.Single(persisted.Allocations);
    }

    [Fact]
    public async Task GetRoles_ReturnsRoleRates()
    {
        var client = _factory.CreateClient();
        var response = await client.GetAsync("/api/roles");
        response.EnsureSuccessStatusCode();

        var rates = await response.Content.ReadFromJsonAsync<Dictionary<string, decimal>>();
        Assert.NotNull(rates);
        Assert.True(rates.ContainsKey("Senior Dev"));
        Assert.Equal(650m, rates["Senior Dev"]);
    }

    [Fact]
    public async Task GetPersonas_ReturnsPersonas()
    {
        var client = _factory.CreateClient();
        var response = await client.GetAsync("/api/personas");
        response.EnsureSuccessStatusCode();

        var personas = await response.Content.ReadFromJsonAsync<List<PersonaEntity>>();
        Assert.NotNull(personas);
        Assert.Contains(personas, p => p.Code == "BidViewer");
        Assert.Contains(personas, p => p.Code == "DeliveryManager");
        Assert.Contains(personas, p => p.Code == "CommercialDirector");
    }

    [Fact]
    public async Task PreviewEstimate_ReturnsBreakdown()
    {
        var client = _factory.CreateClient();
        var dto = new CreateEstimateDto
        {
            Title = $"Preview Test {Guid.NewGuid()}",
            DiscountPercent = 10m,
            ContingencyPercent = 15m,
            VatPercent = 20m,
            Allocations = new List<WorkstreamAllocationDto>
            {
                new() { Workstream = "Discovery", Role = "Senior Dev", Days = 10m, DayRate = 650m }
            }
        };

        var response = await client.PostAsJsonAsync("/api/estimates/preview", dto);
        response.EnsureSuccessStatusCode();

        var breakdown = await response.Content.ReadFromJsonAsync<EstimateBreakdown>();
        Assert.NotNull(breakdown);
        Assert.Equal(6500.00m, breakdown.Subtotal);
        Assert.Equal(747.50m, breakdown.DiscountAmount);
        Assert.Equal(8073.00m, breakdown.GrossTotal);
    }

    [Fact]
    public async Task GetWorkstreams_ReturnsWorkstreamsList()
    {
        var client = _factory.CreateClient();
        var response = await client.GetAsync("/api/workstreams");
        response.EnsureSuccessStatusCode();

        var workstreams = await response.Content.ReadFromJsonAsync<List<string>>();
        Assert.NotNull(workstreams);
        Assert.Contains("Discovery", workstreams);
        Assert.Contains("Alpha", workstreams);
        Assert.Contains("Beta", workstreams);
        Assert.Contains("Live", workstreams);
    }
}
