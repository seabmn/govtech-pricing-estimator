using System.Net;
using System.Net.Http.Json;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using Pricing.Api;
using Pricing.Application;
using Pricing.Infrastructure;

namespace Pricing.Tests;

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
            services.RemoveAll(typeof(IDbContextOptionsConfiguration<EstimatorDbContext>));

            _sqliteConnection = new SqliteConnection("DataSource=:memory:");
            _sqliteConnection.Open();

            services.AddDbContext<EstimatorDbContext>((sp, options) =>
                options.UseSqlite(_sqliteConnection)
                       .AddInterceptors(sp.GetRequiredService<AuditInterceptor>()));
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

    [Fact]
    public async Task RateCard_Workflow_EditDraftPublishAndForbiddenScenarios()
    {
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Add("X-Active-Persona", "CommercialDirector");

        // 1. Publish new draft rate card version
        var createResponse = await client.PostAsJsonAsync("/api/rate-card-versions", new CreateRateCardVersionDto("v1.X", 5.00m));
        Assert.Equal(HttpStatusCode.Created, createResponse.StatusCode);
        var draft = await createResponse.Content.ReadFromJsonAsync<RateCardVersionDto>();
        Assert.NotNull(draft);
        Assert.False(draft.IsLocked);

        // 2. Update rates on draft
        var newRates = new Dictionary<string, decimal> { ["Junior Dev"] = 475m };
        var updateResponse = await client.PutAsJsonAsync($"/api/rate-card-versions/{draft.Id}/rates", new UpdateRateCardRatesDto(newRates));
        Assert.Equal(HttpStatusCode.OK, updateResponse.StatusCode);
        var updated = await updateResponse.Content.ReadFromJsonAsync<RateCardVersionDto>();
        Assert.NotNull(updated);
        Assert.Equal(475m, updated.Rates["Junior Dev"]);

        // 3. Lock & Publish draft
        var publishResponse = await client.PostAsync($"/api/rate-card-versions/{draft.Id}/publish", null);
        Assert.Equal(HttpStatusCode.OK, publishResponse.StatusCode);
        var published = await publishResponse.Content.ReadFromJsonAsync<RateCardVersionDto>();
        Assert.NotNull(published);
        Assert.True(published.IsLocked);

        // 4. Attempt edit on locked rate card -> 409 Conflict
        var editLockedResponse = await client.PutAsJsonAsync($"/api/rate-card-versions/{draft.Id}/rates", new UpdateRateCardRatesDto(newRates));
        Assert.Equal(HttpStatusCode.Conflict, editLockedResponse.StatusCode);

        // 5. Unauthorized edit attempt by BidViewer -> 403 Forbidden
        var forbiddenClient = _factory.CreateClient();
        forbiddenClient.DefaultRequestHeaders.Add("X-Active-Persona", "BidViewer");
        var forbidResponse = await forbiddenClient.PutAsJsonAsync($"/api/rate-card-versions/{draft.Id}/rates", new UpdateRateCardRatesDto(newRates));
        Assert.Equal(HttpStatusCode.Forbidden, forbidResponse.StatusCode);
    }

    [Fact]
    public async Task RepriceLatest_Unauthorized_Returns403()
    {
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Add("X-Active-Persona", "BidViewer");

        var response = await client.PostAsync($"/api/estimates/{Guid.NewGuid()}/reprice-latest", null);
        Assert.Equal(HttpStatusCode.Forbidden, response.StatusCode);
    }

    [Fact]
    public async Task RepriceLatest_NonExistentEstimate_Returns404()
    {
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Add("X-Active-Persona", "CommercialDirector");

        var response = await client.PostAsync($"/api/estimates/{Guid.NewGuid()}/reprice-latest", null);
        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
    }
}
