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

    public async Task<RateCardVersionDto> UpdateRatesAsync(Guid id, Dictionary<string, decimal> rates, CancellationToken cancellationToken)
    {
        var entity = await _context.RateCardVersions
            .Include(v => v.RoleRates)
            .FirstOrDefaultAsync(v => v.Id == id, cancellationToken);

        if (entity == null)
        {
            throw new KeyNotFoundException($"Rate card version {id} not found.");
        }

        if (entity.IsLocked)
        {
            throw new Pricing.Domain.Exceptions.DomainException("Rate card version is locked and immutable.", 409);
        }

        foreach (var kvp in rates)
        {
            var roleRate = entity.RoleRates.FirstOrDefault(r => r.Name.Equals(kvp.Key, StringComparison.OrdinalIgnoreCase));
            if (roleRate != null)
            {
                roleRate.DayRate = kvp.Value;
            }
            else
            {
                entity.RoleRates.Add(new RoleRateEntity
                {
                    RateCardVersionId = entity.Id,
                    Name = kvp.Key,
                    DayRate = kvp.Value,
                    SfiaLevel = "Level 3",
                    Description = "Custom role rate"
                });
            }
        }

        await _context.SaveChangesAsync(cancellationToken);
        return MapToDto(entity);
    }

    public async Task<RateCardVersionDto> PublishVersionAsync(Guid id, CancellationToken cancellationToken)
    {
        var entity = await _context.RateCardVersions
            .Include(v => v.RoleRates)
            .FirstOrDefaultAsync(v => v.Id == id, cancellationToken);

        if (entity == null)
        {
            throw new KeyNotFoundException($"Rate card version {id} not found.");
        }

        if (entity.RoleRates == null || !entity.RoleRates.Any() || entity.RoleRates.Any(r => r.DayRate <= 0))
        {
            throw new Pricing.Domain.Exceptions.DomainException("Cannot publish rate card with missing or invalid role rates.", 400);
        }

        entity.IsLocked = true;
        await _context.SaveChangesAsync(cancellationToken);
        return MapToDto(entity);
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
