using Microsoft.EntityFrameworkCore;
using Pricing.Application;

namespace Pricing.Infrastructure.Repositories;

public class WorkstreamRepository : IWorkstreamRepository
{
    private readonly EstimatorDbContext _context;

    public WorkstreamRepository(EstimatorDbContext context)
    {
        _context = context;
    }

    public async Task<IEnumerable<WorkstreamDataModel>> GetAllAsync(CancellationToken cancellationToken)
    {
        return await _context.Workstreams
            .OrderBy(w => w.SortOrder)
            .Select(w => new WorkstreamDataModel
            {
                Id = w.Id,
                Name = w.Name,
                SortOrder = w.SortOrder
            })
            .ToListAsync(cancellationToken);
    }
}
