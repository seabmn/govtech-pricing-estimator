namespace Pricing.Domain;

public static class RoleRates
{
    public const string JuniorDevRole = "Junior Dev";
    public const string SeniorDevRole = "Senior Dev";
    public const string PrincipalArchitectRole = "Principal Architect";
    public const string DeliveryLeadRole = "Delivery Lead";

    public const decimal JuniorDev = 450m;
    public const decimal SeniorDev = 650m;
    public const decimal PrincipalArchitect = 850m;
    public const decimal DeliveryLead = 750m;

    private static readonly Dictionary<string, decimal> Rates = new(StringComparer.OrdinalIgnoreCase)
    {
        [JuniorDevRole] = JuniorDev,
        [SeniorDevRole] = SeniorDev,
        [PrincipalArchitectRole] = PrincipalArchitect,
        [DeliveryLeadRole] = DeliveryLead,
        ["Junior Developer"] = JuniorDev,
        ["Senior Developer"] = SeniorDev,
    };

    public static IReadOnlyDictionary<string, decimal> All => Rates;

    public static decimal GetRate(string role)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(role);

        if (Rates.TryGetValue(role, out var rate))
        {
            return rate;
        }

        throw new KeyNotFoundException($"Role '{role}' is not recognized.");
    }

    public static bool TryGetRate(string? role, out decimal rate)
    {
        if (string.IsNullOrWhiteSpace(role))
        {
            rate = 0m;
            return false;
        }

        return Rates.TryGetValue(role, out rate);
    }
}
