namespace Pricing.Application;

public interface IRateCardVersionService
{
    Task<IEnumerable<RateCardVersionDto>> GetRateCardVersionsAsync(CancellationToken cancellationToken);
    Task<RateCardVersionDto?> GetActiveRateCardVersionAsync(CancellationToken cancellationToken);
    Task<RateCardVersionDto> PublishRateCardVersionAsync(CreateRateCardVersionDto dto, string? activePersona, CancellationToken cancellationToken);
}
