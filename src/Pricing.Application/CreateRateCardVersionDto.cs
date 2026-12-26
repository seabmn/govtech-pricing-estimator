namespace Pricing.Application;

public record CreateRateCardVersionDto(
    string VersionLabel,
    decimal DefaultAnnualUpliftPercent
);
