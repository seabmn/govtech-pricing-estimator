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

        var persona = _httpContextAccessor.HttpContext?.Request.Headers["X-Active-Persona"].FirstOrDefault() 
                      ?? _httpContextAccessor.HttpContext?.User?.Identity?.Name 
                      ?? "CommercialDirector";
        var correlationId = _httpContextAccessor.HttpContext?.TraceIdentifier ?? Guid.NewGuid().ToString();

        var entries = dbContext.ChangeTracker.Entries<Estimate>().ToList();
        foreach (var entry in entries)
        {
            if (dbContext.Database.IsSqlite() && (entry.State == EntityState.Added || entry.State == EntityState.Modified))
            {
                entry.Entity.RowVersion = Guid.NewGuid().ToByteArray();
            }

            if (entry.State == EntityState.Added)
            {
                var auditEntry = new AuditEntry
                {
                    EstimateId = entry.Entity.Id,
                    ActorPersona = persona,
                    Action = "Created",
                    BeforeGrossTotal = 0m,
                    AfterGrossTotal = entry.Entity.GrossTotal,
                    Summary = $"Created estimate {entry.Entity.Title}",
                    TimestampUtc = DateTime.UtcNow,
                    CorrelationId = correlationId
                };
                dbContext.AuditEntries.Add(auditEntry);
            }
            else if (entry.State == EntityState.Modified)
            {
                var beforeTotal = entry.OriginalValues[nameof(Estimate.GrossTotal)] is decimal val ? val : 0m;
                var auditEntry = new AuditEntry
                {
                    EstimateId = entry.Entity.Id,
                    ActorPersona = persona,
                    Action = "Update",
                    BeforeGrossTotal = beforeTotal,
                    AfterGrossTotal = entry.Entity.GrossTotal,
                    Summary = $"Updated estimate {entry.Entity.Title}",
                    TimestampUtc = DateTime.UtcNow,
                    CorrelationId = correlationId
                };
                dbContext.AuditEntries.Add(auditEntry);
            }
            else if (entry.State == EntityState.Deleted)
            {
                var auditEntry = new AuditEntry
                {
                    EstimateId = entry.Entity.Id,
                    ActorPersona = persona,
                    Action = "Deleted",
                    BeforeGrossTotal = entry.Entity.GrossTotal,
                    AfterGrossTotal = 0m,
                    Summary = $"Deleted estimate {entry.Entity.Title}",
                    TimestampUtc = DateTime.UtcNow,
                    CorrelationId = correlationId
                };
                dbContext.AuditEntries.Add(auditEntry);
            }
        }
    }
}
