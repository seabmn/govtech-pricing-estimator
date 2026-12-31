using Microsoft.EntityFrameworkCore;
using Pricing.Api;
using Pricing.Application;
using Pricing.Domain;
using Pricing.Domain.Entities;
using Pricing.Domain.Exceptions;
using Pricing.Infrastructure;
using Microsoft.AspNetCore.Mvc.Testing;
using System.Net.Http.Json;

namespace Pricing.Tests;

public class EstimateServiceTests
{
    private class FakeAuditRepository : IAuditRepository
    {
        public Task<IEnumerable<AuditEntry>> GetByEstimateIdAsync(Guid estimateId, CancellationToken cancellationToken = default)
        {
            return Task.FromResult(Enumerable.Empty<AuditEntry>());
        }
    }

    private static EstimatorDbContext GetInMemoryDbContext()
    {
        var options = new DbContextOptionsBuilder<EstimatorDbContext>()
            .UseInMemoryDatabase(databaseName: Guid.NewGuid().ToString())
            .Options;
        return new EstimatorDbContext(options);
    }

    [Fact]
    public async Task CreateAndGetEstimate_Success()
    {
        using var dbContext = GetInMemoryDbContext();
        var repo = new SqlEstimateRepository(dbContext);
        var service = new EstimateService(repo, new FakeAuditRepository());

        var dto = new CreateEstimateDto
        {
            Title = "GovTech Portal",
            DiscountPercent = 10m,
            Allocations = new List<WorkstreamAllocationDto>
            {
                new() { Workstream = "Discovery", Role = "Senior Dev", Days = 10m }
            }
        };

        var created = await service.CreateEstimateAsync(dto);
        Assert.NotNull(created);
        Assert.Equal("GovTech Portal", created.Title);
        Assert.Equal(6500.00m, created.Subtotal);
        Assert.Equal(747.50m, created.DiscountAmount);

        var fetched = await service.GetEstimateByIdAsync(created.Id);
        Assert.NotNull(fetched);
        Assert.Equal(created.Id, fetched.Id);
        Assert.Single(fetched.Allocations);
    }

    [Fact]
    public async Task UpdateEstimate_Success()
    {
        using var dbContext = GetInMemoryDbContext();
        var repo = new SqlEstimateRepository(dbContext);
        var service = new EstimateService(repo, new FakeAuditRepository());

        var created = await service.CreateEstimateAsync(new CreateEstimateDto
        {
            Title = "V1",
            Allocations = new List<WorkstreamAllocationDto>
            {
                new() { Workstream = "Core", Role = "Junior Dev", Days = 5m }
            }
        });

        var updatedDto = new UpdateEstimateDto
        {
            Title = "V2",
            DiscountPercent = 5m,
            Allocations = new List<WorkstreamAllocationDto>
            {
                new() { Workstream = "Core", Role = "Junior Dev", Days = 10m }
            }
        };

        var updated = await service.UpdateEstimateAsync(created.Id, updatedDto);
        Assert.NotNull(updated);
        Assert.Equal("V2", updated.Title);
        Assert.Equal(4500.00m, updated.Subtotal);
        Assert.Equal(258.75m, updated.DiscountAmount);
    }

    [Fact]
    public async Task DeleteEstimate_Success()
    {
        using var dbContext = GetInMemoryDbContext();
        var repo = new SqlEstimateRepository(dbContext);
        var service = new EstimateService(repo, new FakeAuditRepository());

        var created = await service.CreateEstimateAsync(new CreateEstimateDto
        {
            Title = "ToDelete",
            Allocations = new List<WorkstreamAllocationDto>()
        });

        var deleted = await service.DeleteEstimateAsync(created.Id);
        Assert.True(deleted);

        var fetched = await service.GetEstimateByIdAsync(created.Id);
        Assert.Null(fetched);
    }

    [Fact]
    public async Task DraftEstimate_LinkedToLockedV1RateCard_CanUpdateAndAllocationsAndUpdateEstimateAndDelete_Success()
    {
        using var dbContext = GetInMemoryDbContext();
        await DbInitializer.SeedAsync(dbContext);

        var v1 = await dbContext.RateCardVersions.FirstAsync(v => v.VersionLabel == "v1.0");
        v1.IsLocked = true;
        await dbContext.SaveChangesAsync();

        var repo = new SqlEstimateRepository(dbContext);
        var service = new EstimateService(repo, new FakeAuditRepository());

        var created = await service.CreateEstimateAsync(new CreateEstimateDto
        {
            Title = "Draft Estimate v1.0 Linked",
            Allocations = new List<WorkstreamAllocationDto>
            {
                new() { Workstream = "Discovery", Role = "Senior Dev", Days = 5m }
            }
        });

        Assert.NotNull(created);

        var updatedAllocations = await service.UpdateAllocationsAsync(created.Id, new UpdateAllocationsDto
        {
            Allocations = new List<WorkstreamAllocationDto>
            {
                new() { Workstream = "Discovery", Role = "Senior Dev", Days = 5m },
                new() { Workstream = "Alpha", Role = "Junior Dev", Days = 10m }
            }
        });

        Assert.NotNull(updatedAllocations);
        Assert.Equal(2, updatedAllocations.Allocations.Count);

        var updatedEstimate = await service.UpdateEstimateAsync(created.Id, new UpdateEstimateDto
        {
            Title = "Updated Draft Estimate v1.0",
            DiscountPercent = 5m,
            Allocations = updatedAllocations.Allocations.Select(a => new WorkstreamAllocationDto
            {
                Workstream = a.Workstream,
                Role = a.Role,
                Days = a.Days,
                DayRate = a.DayRate
            }).ToList()
        });

        Assert.NotNull(updatedEstimate);
        Assert.Equal("Updated Draft Estimate v1.0", updatedEstimate.Title);

        var deleted = await service.DeleteEstimateAsync(created.Id);
        Assert.True(deleted);

        var fetched = await service.GetEstimateByIdAsync(created.Id);
        Assert.Null(fetched);
    }
}

