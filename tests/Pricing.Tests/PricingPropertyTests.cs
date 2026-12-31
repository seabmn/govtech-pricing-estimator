using FsCheck;
using FsCheck.Xunit;
using Pricing.Domain;

namespace Pricing.Tests;

public class PricingPropertyTests
{
    [Property(MaxTest = 100)]
    public void FinancialRounding_GrossEqualsNetPlusVat(
        int daysInt,
        int rateInt,
        int contingencyInt,
        int discountInt)
    {
        decimal days = Math.Abs(daysInt) % 501m; // 0..500
        decimal dayRate = 100m + (Math.Abs(rateInt) % 2401m); // 100..2500
        decimal contingency = Math.Abs(contingencyInt) % 36m; // 0..35%
        decimal discount = Math.Abs(discountInt) % 26m; // 0..25%

        var allocations = new List<WorkstreamAllocation>
        {
            new("Discovery", "Senior Dev", days, dayRate)
        };

        var breakdown = PricingCalculator.Calculate(allocations, discount, contingency, 20.00m);

        Assert.Equal(breakdown.NetTotal + breakdown.VatAmount, breakdown.GrossTotal);
    }
}
