using Pricing.Domain.Entities;

namespace Pricing.Application;

public interface IAuditRepository
{
    Task<IEnumerable<AuditEntry>> GetByEstimateIdAsync(Guid estimateId, CancellationToken cancellationToken = default);
}
