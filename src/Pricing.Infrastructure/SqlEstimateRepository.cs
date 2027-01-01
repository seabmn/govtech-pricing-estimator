using Microsoft.EntityFrameworkCore;
using Pricing.Application;
using Pricing.Domain;

namespace Pricing.Infrastructure;

public class SqlEstimateRepository : IEstimateRepository
{
    private readonly EstimatorDbContext _context;

    public SqlEstimateRepository(EstimatorDbContext context)
    {
        _context = context;
    }

    public async Task<IEnumerable<EstimateDataModel>> GetAllAsync(CancellationToken cancellationToken = default)
    {
        var estimates = await _context.Estimates
            .Include(e => e.RateCardVersion)
            .Include(e => e.Allocations)
            .OrderByDescending(e => e.CreatedAt)
            .ToListAsync(cancellationToken);

        return estimates.Select(MapToModel);
    }

    public async Task<EstimateDataModel?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default)
    {
        var estimate = await _context.Estimates
            .AsNoTracking()
            .Include(e => e.RateCardVersion)
            .Include(e => e.Allocations)
            .FirstOrDefaultAsync(e => e.Id == id, cancellationToken);

        return estimate == null ? null : MapToModel(estimate);
    }

    public async Task<Guid> CreateAsync(EstimateDataModel estimate, CancellationToken cancellationToken = default)
    {
        var versionId = estimate.RateCardVersionId;
        if (versionId == Guid.Empty)
        {
            var latest = await _context.RateCardVersions
                .OrderByDescending(v => v.EffectiveFromUtc)
                .FirstOrDefaultAsync(cancellationToken);
            if (latest == null)
            {
                latest = new RateCardVersionEntity
                {
                    Id = Guid.NewGuid(),
                    VersionLabel = "v1.0",
                    EffectiveFromUtc = DateTime.UtcNow,
                    IsLocked = false
                };
                _context.RateCardVersions.Add(latest);
                await _context.SaveChangesAsync(cancellationToken);
            }
            versionId = latest.Id;
        }

        var entity = new Estimate
        {
            Id = estimate.Id == Guid.Empty ? Guid.NewGuid() : estimate.Id,
            Title = estimate.Title,
            Model = estimate.Model,
            RiskFactors = estimate.RiskFactors ?? new List<string>(),
            RateCardVersionId = versionId,
            IsLocked = estimate.IsLocked,
            Subtotal = estimate.Subtotal,
            DiscountPercent = estimate.DiscountPercent,
            DiscountAmount = estimate.DiscountAmount,
            DiscountedSubtotal = estimate.DiscountedSubtotal,
            ContingencyPercent = estimate.ContingencyPercent,
            ContingencyAmount = estimate.ContingencyAmount,
            NetTotal = estimate.NetTotal,
            VatPercent = estimate.VatPercent,
            VatAmount = estimate.VatAmount,
            GrossTotal = estimate.GrossTotal,
            CreatedAt = estimate.CreatedAt == default ? DateTime.UtcNow : estimate.CreatedAt,
            UpdatedAt = estimate.UpdatedAt,
            Allocations = estimate.Allocations.Select(a => new EstimateAllocation
            {
                Id = a.Id == Guid.Empty ? Guid.NewGuid() : a.Id,
                Workstream = a.Workstream,
                Role = a.Role,
                Days = a.Days,
                DayRate = ResolveDayRate(a.DayRate, a.Role),
                TotalCost = a.TotalCost
            }).ToList()
        };

        _context.Estimates.Add(entity);
        await _context.SaveChangesAsync(cancellationToken);
        estimate.Id = entity.Id;
        estimate.RateCardVersionId = versionId;
        return entity.Id;
    }

    public async Task UpdateAsync(EstimateDataModel estimate, CancellationToken cancellationToken = default)
    {
        var existing = await _context.Estimates
            .Include(e => e.Allocations)
            .FirstOrDefaultAsync(e => e.Id == estimate.Id, cancellationToken);

        if (existing == null)
        {
            throw new KeyNotFoundException($"Estimate with ID {estimate.Id} was not found.");
        }

        _context.EstimateAllocations.RemoveRange(existing.Allocations);

        existing.Title = estimate.Title;
        existing.Model = estimate.Model;
        existing.RiskFactors = estimate.RiskFactors ?? new List<string>();
        existing.IsLocked = estimate.IsLocked;
        existing.Subtotal = estimate.Subtotal;
        existing.DiscountPercent = estimate.DiscountPercent;
        existing.DiscountAmount = estimate.DiscountAmount;
        existing.DiscountedSubtotal = estimate.DiscountedSubtotal;
        existing.ContingencyPercent = estimate.ContingencyPercent;
        existing.ContingencyAmount = estimate.ContingencyAmount;
        existing.NetTotal = estimate.NetTotal;
        existing.VatPercent = estimate.VatPercent;
        existing.VatAmount = estimate.VatAmount;
        existing.GrossTotal = estimate.GrossTotal;
        existing.UpdatedAt = estimate.UpdatedAt ?? DateTime.UtcNow;

        foreach (var a in estimate.Allocations)
        {
            _context.EstimateAllocations.Add(new EstimateAllocation
            {
                Id = a.Id == Guid.Empty ? Guid.NewGuid() : a.Id,
                EstimateId = existing.Id,
                Workstream = a.Workstream,
                Role = a.Role,
                Days = a.Days,
                DayRate = ResolveDayRate(a.DayRate, a.Role),
                TotalCost = a.TotalCost
            });
        }

        await _context.SaveChangesAsync(cancellationToken);
    }

    public async Task<bool> DeleteAsync(Guid id, CancellationToken cancellationToken = default)
    {
        var entity = await _context.Estimates.FindAsync(new object[] { id }, cancellationToken);
        if (entity == null)
        {
            return false;
        }

        _context.Estimates.Remove(entity);
        await _context.SaveChangesAsync(cancellationToken);
        return true;
    }

    public async Task<bool> TitleExistsAsync(string title, Guid? excludeId, CancellationToken cancellationToken = default)
    {
        return await _context.Estimates
            .AnyAsync(e => e.Title.ToLower() == title.ToLower() && (excludeId == null || e.Id != excludeId), cancellationToken);
    }

    private static EstimateDataModel MapToModel(Estimate entity)
    {
        return new EstimateDataModel
        {
            Id = entity.Id,
            Title = entity.Title,
            Model = entity.Model,
            RiskFactors = entity.RiskFactors ?? new List<string>(),
            RateCardVersionId = entity.RateCardVersionId ?? Guid.Empty,
            RateCardVersionLabel = entity.RateCardVersion?.VersionLabel ?? "v1.0",
            IsLocked = entity.IsLocked || (entity.RateCardVersion?.IsLocked ?? false),
            Subtotal = entity.Subtotal,
            DiscountPercent = entity.DiscountPercent,
            DiscountAmount = entity.DiscountAmount,
            DiscountedSubtotal = entity.DiscountedSubtotal,
            ContingencyPercent = entity.ContingencyPercent,
            ContingencyAmount = entity.ContingencyAmount,
            NetTotal = entity.NetTotal,
            VatPercent = entity.VatPercent,
            VatAmount = entity.VatAmount,
            GrossTotal = entity.GrossTotal,
            CreatedAt = entity.CreatedAt,
            UpdatedAt = entity.UpdatedAt,
            Allocations = entity.Allocations.Select(a => new EstimateAllocationDataModel
            {
                Id = a.Id,
                Workstream = a.Workstream,
                Role = a.Role,
                Days = a.Days,
                DayRate = a.DayRate,
                TotalCost = a.TotalCost
            }).ToList()
        };
    }

    private static decimal ResolveDayRate(decimal inputRate, string role)
    {
        if (inputRate > 0)
        {
            return inputRate;
        }
        return RoleRates.TryGetRate(role, out var rate) ? rate : 500m;
    }
}


