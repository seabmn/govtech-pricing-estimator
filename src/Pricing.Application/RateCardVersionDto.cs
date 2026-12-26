namespace Pricing.Application;

public record RateCardVersionDto(
    Guid Id,
    string VersionLabel,
    DateTime EffectiveFromUtc,
    decimal DefaultAnnualUpliftPercent,
    bool IsLocked,
    string CreatedByPersona,
    Dictionary<string, decimal> Rates,
    List<RoleRateDetailDto> RoleRateDetails
);

public record RoleRateDetailDto(
    string Name,
    decimal DayRate,
    string SfiaLevel,
    string Description
);
