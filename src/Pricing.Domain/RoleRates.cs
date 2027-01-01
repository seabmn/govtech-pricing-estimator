namespace Pricing.Domain;

public static class RoleRates
{
    public const string JuniorDevRole = "Junior Dev";
    public const string SeniorDevRole = "Senior Dev";
    public const string PrincipalArchitectRole = "Principal Architect";
    public const string DeliveryProjectManagerRole = "Delivery / Project Manager";
    public const string UxDesignerRole = "UX Designer";
    public const string QaTesterRole = "QA Tester";
    public const string BusinessAnalystRole = "Business Analyst";

    public const decimal JuniorDev = 450m;
    public const decimal SeniorDev = 650m;
    public const decimal PrincipalArchitect = 850m;
    public const decimal DeliveryProjectManager = 750m;
    public const decimal UxDesigner = 600m;
    public const decimal QaTester = 500m;
    public const decimal BusinessAnalyst = 575m;

    private static readonly Dictionary<string, decimal> Rates = new(StringComparer.OrdinalIgnoreCase)
    {
        [JuniorDevRole] = JuniorDev,
        [SeniorDevRole] = SeniorDev,
        [PrincipalArchitectRole] = PrincipalArchitect,
        [DeliveryProjectManagerRole] = DeliveryProjectManager,
        [UxDesignerRole] = UxDesigner,
        [QaTesterRole] = QaTester,
        [BusinessAnalystRole] = BusinessAnalyst,
        ["Junior Developer"] = JuniorDev,
        ["Senior Developer"] = SeniorDev,
        ["Delivery Lead"] = DeliveryProjectManager,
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

    private static readonly Dictionary<string, decimal> InternalRates = new(StringComparer.OrdinalIgnoreCase)
    {
        [JuniorDevRole] = 300m,
        [SeniorDevRole] = 420m,
        [PrincipalArchitectRole] = 550m,
        [DeliveryProjectManagerRole] = 480m,
        [UxDesignerRole] = 390m,
        [QaTesterRole] = 325m,
        [BusinessAnalystRole] = 375m,
        ["Junior Developer"] = 300m,
        ["Senior Developer"] = 420m,
        ["Delivery Lead"] = 480m,
    };

    public static decimal GetInternalRate(string role)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(role);
        if (InternalRates.TryGetValue(role, out var rate))
        {
            return rate;
        }
        return GetRate(role) * 0.65m;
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
