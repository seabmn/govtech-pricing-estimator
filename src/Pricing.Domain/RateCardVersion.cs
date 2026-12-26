namespace Pricing.Domain;

public record RateCardVersion(
    Guid Id,
    string VersionLabel,
    DateTime EffectiveFromUtc,
    decimal DefaultAnnualUpliftPercent,
    bool IsLocked,
    string CreatedByPersona
);
