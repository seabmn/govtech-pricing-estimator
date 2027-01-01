using Pricing.Domain;
using Pricing.Domain.Exceptions;

namespace Pricing.Application;

public class EstimateService : IEstimateService
{
    private readonly IEstimateRepository _repository;
    private readonly IAuditRepository _auditRepository;
    private readonly IRateCardVersionRepository _rateCardVersionRepository;

    public EstimateService(IEstimateRepository repository, IAuditRepository auditRepository, IRateCardVersionRepository rateCardVersionRepository)
    {
        _repository = repository;
        _auditRepository = auditRepository;
        _rateCardVersionRepository = rateCardVersionRepository;
    }

    public async Task<IEnumerable<AuditEntryDto>> GetAuditEntriesAsync(Guid estimateId, CancellationToken cancellationToken = default)
    {
        var entries = await _auditRepository.GetByEstimateIdAsync(estimateId, cancellationToken);
        return entries.Select(e => new AuditEntryDto
        {
            Id = e.Id,
            EstimateId = e.EstimateId,
            ActorPersona = e.ActorPersona,
            Action = e.Action,
            BeforeGrossTotal = e.BeforeGrossTotal,
            AfterGrossTotal = e.AfterGrossTotal,
            Summary = e.Summary,
            TimestampUtc = e.TimestampUtc,
            CorrelationId = e.CorrelationId
        });
    }

    public async Task<IEnumerable<EstimateDto>> ListEstimatesAsync(CancellationToken cancellationToken = default)
    {
        var models = await _repository.GetAllAsync(cancellationToken);
        return models.Select(MapToDto);
    }

    public async Task<EstimateDto?> GetEstimateByIdAsync(Guid id, CancellationToken cancellationToken = default)
    {
        var model = await _repository.GetByIdAsync(id, cancellationToken);
        return model == null ? null : MapToDto(model);
    }

    public async Task<EstimateDto> CreateEstimateAsync(CreateEstimateDto dto, CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(dto);

        if (await _repository.TitleExistsAsync(dto.Title, null, cancellationToken))
        {
            var suggested = await GetSuggestedTitleAsync(dto.Title, cancellationToken);
            throw new DuplicateTitleException($"Estimate with title '{dto.Title}' already exists.", suggested);
        }

        var domainAllocations = dto.Allocations.Select(a => 
            new WorkstreamAllocation(
                a.Workstream,
                a.Role,
                a.Days,
                ResolveDayRate(a.DayRate, a.Role),
                RoleRates.GetInternalRate(a.Role)
            )).ToList();

        var breakdown = PricingCalculator.Calculate(
            domainAllocations,
            dto.DiscountPercent,
            dto.ContingencyPercent,
            dto.VatPercent,
            dto.Model,
            dto.RiskFactors);

        var model = new EstimateDataModel
        {
            Id = Guid.NewGuid(),
            Title = dto.Title,
            Model = breakdown.Model,
            RiskFactors = breakdown.RiskFactors.ToList(),
            Subtotal = breakdown.Subtotal,
            DiscountPercent = breakdown.DiscountPercent,
            DiscountAmount = breakdown.DiscountAmount,
            DiscountedSubtotal = breakdown.DiscountedSubtotal,
            ContingencyPercent = breakdown.ContingencyPercent,
            ContingencyAmount = breakdown.ContingencyAmount,
            NetTotal = breakdown.NetTotal,
            VatPercent = breakdown.VatPercent,
            VatAmount = breakdown.VatAmount,
            GrossTotal = breakdown.GrossTotal,
            CreatedAt = DateTime.UtcNow,
            Allocations = breakdown.Allocations.Select(a => new EstimateAllocationDataModel
            {
                Id = Guid.NewGuid(),
                Workstream = a.Workstream,
                Role = a.Role,
                Days = a.Days,
                DayRate = a.DayRate,
                TotalCost = a.TotalCost
            }).ToList()
        };

        await _repository.CreateAsync(model, cancellationToken);
        return MapToDto(model);
    }

    private async Task<string> GetSuggestedTitleAsync(string title, CancellationToken cancellationToken)
    {
        var existingTitles = await _repository.GetAllAsync(cancellationToken);
        var similarTitles = existingTitles.Select(e => e.Title)
            .Where(t => t == title || t.StartsWith(title + " v"))
            .ToList();

        if (!similarTitles.Any()) return title + " v2";

        var versions = similarTitles
            .Select(t =>
            {
                if (t == title) return 1;
                var suffix = t.Substring((title + " v").Length);
                return int.TryParse(suffix, out var v) ? v : 0;
            })
            .ToList();

        return $"{title} v{versions.Max() + 1}";
    }

    public async Task<EstimateDto?> UpdateEstimateAsync(Guid id, UpdateEstimateDto dto, CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(dto);

        var existing = await _repository.GetByIdAsync(id, cancellationToken);
        if (existing == null)
        {
            return null;
        }

        if (existing.Title != dto.Title && await _repository.TitleExistsAsync(dto.Title, id, cancellationToken))
        {
            var suggested = await GetSuggestedTitleAsync(dto.Title, cancellationToken);
            throw new DuplicateTitleException($"Estimate with title '{dto.Title}' already exists.", suggested);
        }

        var domainAllocations = dto.Allocations.Select(a =>
            new WorkstreamAllocation(
                a.Workstream,
                a.Role,
                a.Days,
                ResolveDayRate(a.DayRate, a.Role),
                RoleRates.GetInternalRate(a.Role)
            )).ToList();

        var breakdown = PricingCalculator.Calculate(
            domainAllocations,
            dto.DiscountPercent,
            dto.ContingencyPercent,
            dto.VatPercent,
            dto.Model,
            dto.RiskFactors);

        existing.Title = dto.Title;
        existing.Model = breakdown.Model;
        existing.RiskFactors = breakdown.RiskFactors.ToList();
        existing.Subtotal = breakdown.Subtotal;
        existing.DiscountPercent = breakdown.DiscountPercent;
        existing.DiscountAmount = breakdown.DiscountAmount;
        existing.DiscountedSubtotal = breakdown.DiscountedSubtotal;
        existing.ContingencyPercent = breakdown.ContingencyPercent;
        existing.ContingencyAmount = breakdown.ContingencyAmount;
        existing.NetTotal = breakdown.NetTotal;
        existing.VatPercent = breakdown.VatPercent;
        existing.VatAmount = breakdown.VatAmount;
        existing.GrossTotal = breakdown.GrossTotal;
        existing.UpdatedAt = DateTime.UtcNow;
        existing.Allocations = breakdown.Allocations.Select(a => new EstimateAllocationDataModel
        {
            Id = Guid.NewGuid(),
            Workstream = a.Workstream,
            Role = a.Role,
            Days = a.Days,
            DayRate = a.DayRate,
            TotalCost = a.TotalCost
        }).ToList();

        await _repository.UpdateAsync(existing, cancellationToken);
        return MapToDto(existing);
    }

    public async Task<EstimateDto?> UpdateAllocationsAsync(Guid id, UpdateAllocationsDto dto, CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(dto);

        var existing = await _repository.GetByIdAsync(id, cancellationToken);
        if (existing == null)
        {
            return null;
        }

        var domainAllocations = dto.Allocations.Select(a =>
            new WorkstreamAllocation(
                a.Workstream,
                a.Role,
                a.Days,
                ResolveDayRate(a.DayRate, a.Role),
                RoleRates.GetInternalRate(a.Role)
            )).ToList();

        var breakdown = PricingCalculator.Calculate(
            domainAllocations,
            existing.DiscountPercent,
            existing.ContingencyPercent,
            existing.VatPercent,
            existing.Model,
            existing.RiskFactors);

        existing.Subtotal = breakdown.Subtotal;
        existing.DiscountAmount = breakdown.DiscountAmount;
        existing.DiscountedSubtotal = breakdown.DiscountedSubtotal;
        existing.ContingencyAmount = breakdown.ContingencyAmount;
        existing.NetTotal = breakdown.NetTotal;
        existing.VatAmount = breakdown.VatAmount;
        existing.GrossTotal = breakdown.GrossTotal;
        existing.UpdatedAt = DateTime.UtcNow;
        existing.Allocations = breakdown.Allocations.Select(a => new EstimateAllocationDataModel
        {
            Id = Guid.NewGuid(),
            Workstream = a.Workstream,
            Role = a.Role,
            Days = a.Days,
            DayRate = a.DayRate,
            TotalCost = a.TotalCost
        }).ToList();

        await _repository.UpdateAsync(existing, cancellationToken);
        return MapToDto(existing);
    }

    public async Task<bool> DeleteEstimateAsync(Guid id, CancellationToken cancellationToken = default)
    {
        var existing = await _repository.GetByIdAsync(id, cancellationToken);
        if (existing == null)
        {
            return false;
        }

        return await _repository.DeleteAsync(id, cancellationToken);
    }

    public async Task<EstimateDto?> RepriceLatestAsync(Guid id, string? activePersona, CancellationToken cancellationToken = default)
    {
        var estimate = await _repository.GetByIdAsync(id, cancellationToken);
        if (estimate == null)
        {
            return null;
        }

        if (estimate.IsLocked)
        {
            throw new DomainException("Estimate is locked and cannot be repriced.", 409);
        }

        var latestVersion = await _rateCardVersionRepository.GetActiveLatestAsync(cancellationToken);
        if (latestVersion == null)
        {
            throw new DomainException("No rate card versions found.", 400);
        }

        if (estimate.RateCardVersionId == latestVersion.Id)
        {
            throw new DomainException("Estimate is already on the latest rate card version.", 409);
        }

        foreach (var alloc in estimate.Allocations)
        {
            if (latestVersion.Rates.TryGetValue(alloc.Role, out var newRate))
            {
                alloc.DayRate = newRate;
            }
            alloc.TotalCost = alloc.Days * alloc.DayRate;
        }

        estimate.RateCardVersionId = latestVersion.Id;
        estimate.RateCardVersionLabel = latestVersion.VersionLabel;

        var domainAllocations = estimate.Allocations.Select(a =>
            new WorkstreamAllocation(
                a.Workstream,
                a.Role,
                a.Days,
                a.DayRate,
                RoleRates.GetInternalRate(a.Role)
            )).ToList();

        var breakdown = PricingCalculator.Calculate(
            domainAllocations,
            estimate.DiscountPercent,
            estimate.ContingencyPercent,
            estimate.VatPercent,
            estimate.Model,
            estimate.RiskFactors);

        estimate.Subtotal = breakdown.Subtotal;
        estimate.DiscountAmount = breakdown.DiscountAmount;
        estimate.DiscountedSubtotal = breakdown.DiscountedSubtotal;
        estimate.ContingencyAmount = breakdown.ContingencyAmount;
        estimate.NetTotal = breakdown.NetTotal;
        estimate.VatAmount = breakdown.VatAmount;
        estimate.GrossTotal = breakdown.GrossTotal;
        estimate.UpdatedAt = DateTime.UtcNow;

        await _repository.UpdateAsync(estimate, cancellationToken);
        return MapToDto(estimate);
    }

    private static EstimateDto MapToDto(EstimateDataModel model)
    {
        return new EstimateDto
        {
            Id = model.Id,
            Title = model.Title,
            Model = model.Model,
            RiskFactors = model.RiskFactors ?? new List<string>(),
            RateCardVersionId = model.RateCardVersionId,
            RateCardVersionLabel = string.IsNullOrWhiteSpace(model.RateCardVersionLabel) ? "v1.0" : model.RateCardVersionLabel,
            IsLocked = model.IsLocked,
            Subtotal = model.Subtotal,
            DiscountPercent = model.DiscountPercent,
            DiscountAmount = model.DiscountAmount,
            DiscountedSubtotal = model.DiscountedSubtotal,
            ContingencyPercent = model.ContingencyPercent,
            ContingencyAmount = model.ContingencyAmount,
            NetTotal = model.NetTotal,
            VatPercent = model.VatPercent,
            VatAmount = model.VatAmount,
            GrossTotal = model.GrossTotal,
            CreatedAt = model.CreatedAt,
            UpdatedAt = model.UpdatedAt,
            Allocations = model.Allocations.Select(a => new WorkstreamAllocationDto
            {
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
        return RoleRates.TryGetRate(role, out var rate) ? rate : 0m;
    }
}
