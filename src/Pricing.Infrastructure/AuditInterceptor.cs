using Microsoft.AspNetCore.Http;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Diagnostics;
using Pricing.Domain.Entities;

namespace Pricing.Infrastructure;

public class AuditInterceptor : SaveChangesInterceptor
{
    private readonly IHttpContextAccessor _httpContextAccessor;

    public AuditInterceptor(IHttpContextAccessor httpContextAccessor)
    {
        _httpContextAccessor = httpContextAccessor;
    }

    public override InterceptionResult<int> SavingChanges(DbContextEventData eventData, InterceptionResult<int> result)
    {
        OnBeforeSaveChanges(eventData.Context);
        return base.SavingChanges(eventData, result);
    }

    public override ValueTask<InterceptionResult<int>> SavingChangesAsync(DbContextEventData eventData, InterceptionResult<int> result, CancellationToken cancellationToken = default)
    {
        OnBeforeSaveChanges(eventData.Context);
        return base.SavingChangesAsync(eventData, result, cancellationToken);
    }

    private void OnBeforeSaveChanges(DbContext? context)
    {
        if (context is not EstimatorDbContext dbContext) return;

        var entries = dbContext.ChangeTracker.Entries<Estimate>();
        foreach (var entry in entries)
        {
            if (entry.State == EntityState.Modified)
            {
                var auditEntry = new AuditEntry
                {
                    EstimateId = entry.Entity.Id,
                    ActorPersona = _httpContextAccessor.HttpContext?.User?.Identity?.Name ?? "Unknown",
                    Action = "Update",
                    BeforeGrossTotal = (decimal)entry.OriginalValues[nameof(Estimate.GrossTotal)]!,
                    AfterGrossTotal = entry.Entity.GrossTotal,
                    Summary = $"Updated estimate {entry.Entity.Title}",
                    TimestampUtc = DateTime.UtcNow,
                    CorrelationId = _httpContextAccessor.HttpContext?.TraceIdentifier ?? Guid.NewGuid().ToString()
                };
                dbContext.AuditEntries.Add(auditEntry);
            }
        }
    }
}
