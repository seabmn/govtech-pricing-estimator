using Microsoft.EntityFrameworkCore;
using Pricing.Application;

namespace Pricing.Infrastructure.Repositories;

public class PersonaRepository : IPersonaRepository
{
    private readonly EstimatorDbContext _context;

    public PersonaRepository(EstimatorDbContext context)
    {
        _context = context;
    }

    public async Task<IEnumerable<PersonaDataModel>> GetAllAsync(CancellationToken cancellationToken)
    {
        return await _context.Personas
            .Select(p => new PersonaDataModel
            {
                Code = p.Code,
                Name = p.Name,
                Description = p.Description,
                CanSave = p.CanSave,
                CanDelete = p.CanDelete,
                CanEditRateCard = p.CanEditRateCard,
                CanRePrice = p.CanRePrice,
                MaxDiscount = p.MaxDiscount
            })
            .ToListAsync(cancellationToken);
    }

    public async Task<bool> EnsureCreatedAsync(CancellationToken cancellationToken)
    {
        return await _context.Database.EnsureCreatedAsync(cancellationToken);
    }
}
