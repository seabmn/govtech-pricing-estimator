namespace Pricing.Application;

public record UpdateRateCardRatesDto(
    Dictionary<string, decimal> Rates
);
