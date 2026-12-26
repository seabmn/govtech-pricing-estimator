using Microsoft.EntityFrameworkCore;
using Pricing.Application;

namespace Pricing.Infrastructure.Repositories;

public class RateCardVersionRepository : IRateCardVersionRepository
{
    private readonly EstimatorDbContext _context;

    public RateCardVersionRepository(EstimatorDbContext context)
    {
        _context = context;
    }

    public async Task<IEnumerable<RateCardVersionDto>> GetAllAsync(CancellationToken cancellationToken)
    {
        var versions = await _context.RateCardVersions
            .Include(v => v.RoleRates)
            .OrderByDescending(v => v.EffectiveFromUtc)
            .ToListAsync(cancellationToken);

        return versions.Select(MapToDto);
    }

    public async Task<RateCardVersionDto?> GetByIdAsync(Guid id, CancellationToken cancellationToken)
    {
        var version = await _context.RateCardVersions
            .Include(v => v.RoleRates)
            .FirstOrDefaultAsync(v => v.Id == id, cancellationToken);

        return version != null ? MapToDto(version) : null;
    }

    public async Task<RateCardVersionDto?> GetActiveLatestAsync(CancellationToken cancellationToken)
    {
        var version = await _context.RateCardVersions
            .Include(v => v.RoleRates)
            .OrderByDescending(v => v.EffectiveFromUtc)
            .FirstOrDefaultAsync(cancellationToken);

        return version != null ? MapToDto(version) : null;
    }

    public async Task<RateCardVersionDto> CreateAsync(CreateRateCardVersionDto dto, string createdByPersona, CancellationToken cancellationToken)
    {
        var latest = await _context.RateCardVersions
            .Include(v => v.RoleRates)
            .OrderByDescending(v => v.EffectiveFromUtc)
            .FirstOrDefaultAsync(cancellationToken);

        var suffix = latest != null ? "1" : "0";
        var label = string.IsNullOrWhiteSpace(dto.VersionLabel) ? $"v1.{suffix}" : dto.VersionLabel;

        var newVersion = new RateCardVersionEntity
        {
            Id = Guid.NewGuid(),
            VersionLabel = label,
            EffectiveFromUtc = DateTime.UtcNow,
            DefaultAnnualUpliftPercent = dto.DefaultAnnualUpliftPercent,
            IsLocked = false,
            CreatedByPersona = createdByPersona
        };

        if (latest != null)
        {
            foreach (var r in latest.RoleRates)
            {
                newVersion.RoleRates.Add(new RoleRateEntity
                {
                    RateCardVersionId = newVersion.Id,
                    Name = r.Name,
                    DayRate = r.DayRate,
                    SfiaLevel = r.SfiaLevel,
                    Description = r.Description
                });
            }
        }

        _context.RateCardVersions.Add(newVersion);
        await _context.SaveChangesAsync(cancellationToken);

        return MapToDto(newVersion);
    }

    public async Task<bool> IsReferencedByEstimatesAsync(Guid rateCardVersionId, CancellationToken cancellationToken)
    {
        return await _context.Estimates.AnyAsync(e => e.RateCardVersionId == rateCardVersionId, cancellationToken);
    }

    private static RateCardVersionDto MapToDto(RateCardVersionEntity entity)
    {
        var rates = entity.RoleRates.ToDictionary(r => r.Name, r => r.DayRate, StringComparer.OrdinalIgnoreCase);
        var details = entity.RoleRates.Select(r => new RoleRateDetailDto(r.Name, r.DayRate, r.SfiaLevel, r.Description)).ToList();

        return new RateCardVersionDto(
            entity.Id,
            entity.VersionLabel,
            entity.EffectiveFromUtc,
            entity.DefaultAnnualUpliftPercent,
            entity.IsLocked,
            entity.CreatedByPersona,
            rates,
            details
        );
    }
}
