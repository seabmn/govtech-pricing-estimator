using Microsoft.EntityFrameworkCore;
using Pricing.Application;
using Pricing.Domain.Entities;

namespace Pricing.Infrastructure.Repositories;

public class SqlAuditRepository : IAuditRepository
{
    private readonly EstimatorDbContext _context;

    public SqlAuditRepository(EstimatorDbContext context)
    {
        _context = context;
    }

    public async Task<IEnumerable<AuditEntry>> GetByEstimateIdAsync(Guid estimateId, CancellationToken cancellationToken = default)
    {
        return await _context.AuditEntries
            .Where(a => a.EstimateId == estimateId)
            .OrderByDescending(a => a.TimestampUtc)
            .ToListAsync(cancellationToken);
    }
}
