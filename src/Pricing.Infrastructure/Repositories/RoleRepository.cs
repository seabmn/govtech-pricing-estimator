using Microsoft.EntityFrameworkCore;
using Pricing.Application;

namespace Pricing.Infrastructure.Repositories;

public class RoleRepository : IRoleRepository
{
    private readonly EstimatorDbContext _context;

    public RoleRepository(EstimatorDbContext context)
    {
        _context = context;
    }

    public async Task<IDictionary<string, decimal>> GetAllAsync(CancellationToken cancellationToken)
    {
        return await _context.RoleRates.ToDictionaryAsync(r => r.Name, r => r.DayRate, StringComparer.OrdinalIgnoreCase, cancellationToken);
    }
}
