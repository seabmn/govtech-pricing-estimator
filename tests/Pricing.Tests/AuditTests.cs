using Microsoft.EntityFrameworkCore;
using Pricing.Infrastructure;
using Pricing.Domain.Entities;
using Microsoft.AspNetCore.Http;
using Microsoft.EntityFrameworkCore.Diagnostics;

namespace Pricing.Tests;

public class AuditTests
{
    private class FakeHttpContextAccessor : IHttpContextAccessor
    {
        public HttpContext? HttpContext { get; set; }
    }

    [Fact]
    public async Task AuditInterceptor_CapturesCreatedEstimate()
    {
        // Arrange
        var httpContext = new DefaultHttpContext();
        httpContext.Request.Headers["X-Active-Persona"] = "TestPersona";
        
        var fakeHttpContextAccessor = new FakeHttpContextAccessor { HttpContext = httpContext };

        var auditInterceptor = new AuditInterceptor(fakeHttpContextAccessor);

        var options = new DbContextOptionsBuilder<EstimatorDbContext>()
            .UseInMemoryDatabase(databaseName: Guid.NewGuid().ToString())
            .AddInterceptors(auditInterceptor)
            .Options;

        using var dbContext = new EstimatorDbContext(options);

        // Act
        var estimate = new Estimate
        {
            Id = Guid.NewGuid(),
            Title = "New Estimate",
            GrossTotal = 1000m
        };
        dbContext.Estimates.Add(estimate);
        await dbContext.SaveChangesAsync();

        // Assert
        var auditEntries = await dbContext.AuditEntries.ToListAsync();
        Assert.Single(auditEntries);
        Assert.Equal("Created", auditEntries[0].Action);
        Assert.Equal("TestPersona", auditEntries[0].ActorPersona);
        Assert.Equal(estimate.Id, auditEntries[0].EstimateId);
    }
}
