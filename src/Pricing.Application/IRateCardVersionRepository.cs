namespace Pricing.Application;

public interface IRateCardVersionRepository
{
    Task<IEnumerable<RateCardVersionDto>> GetAllAsync(CancellationToken cancellationToken);
    Task<RateCardVersionDto?> GetByIdAsync(Guid id, CancellationToken cancellationToken);
    Task<RateCardVersionDto?> GetActiveLatestAsync(CancellationToken cancellationToken);
    Task<RateCardVersionDto> CreateAsync(CreateRateCardVersionDto dto, string createdByPersona, CancellationToken cancellationToken);
    Task<bool> IsReferencedByEstimatesAsync(Guid rateCardVersionId, CancellationToken cancellationToken);
    Task<RateCardVersionDto> UpdateRatesAsync(Guid id, Dictionary<string, decimal> rates, CancellationToken cancellationToken);
    Task<RateCardVersionDto> PublishVersionAsync(Guid id, CancellationToken cancellationToken);
}
