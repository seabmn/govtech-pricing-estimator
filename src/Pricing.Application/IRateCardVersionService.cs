namespace Pricing.Application;

public interface IRateCardVersionService
{
    Task<IEnumerable<RateCardVersionDto>> GetRateCardVersionsAsync(CancellationToken cancellationToken);
    Task<RateCardVersionDto?> GetActiveRateCardVersionAsync(CancellationToken cancellationToken);
    Task<RateCardVersionDto> PublishRateCardVersionAsync(CreateRateCardVersionDto dto, string? activePersona, CancellationToken cancellationToken);
    Task<RateCardVersionDto> UpdateRatesAsync(Guid id, Dictionary<string, decimal> rates, string? activePersona, CancellationToken cancellationToken);
    Task<RateCardVersionDto> PublishVersionAsync(Guid id, string? activePersona, CancellationToken cancellationToken);
}
