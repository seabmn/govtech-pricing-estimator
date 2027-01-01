using FsCheck;
using FsCheck.Xunit;
using Pricing.Domain;
using Pricing.Domain.Exceptions;
using Xunit;

namespace Pricing.Tests;

public class PricingPropertyTests
{
    [Property(MaxTest = 100)]
    public void FinancialRounding_GrossEqualsNetPlusVat(
        int daysInt,
        int rateInt,
        int contingencyInt,
        int discountInt,
        bool isFixedPrice)
    {
        decimal days = Math.Abs(daysInt) % 501m; // 0..500
        decimal dayRate = 100m + (Math.Abs(rateInt) % 2401m); // 100..2500
        CommercialModel model = isFixedPrice ? CommercialModel.FixedPrice : CommercialModel.TimeAndMaterials;
        decimal contingency = model == CommercialModel.TimeAndMaterials 
            ? 0m 
            : 10.00m + (Math.Abs(contingencyInt) % 26m); // 10..35%
        decimal discount = Math.Abs(discountInt) % 26m; // 0..25%

        var allocations = new List<WorkstreamAllocation>
        {
            new("Discovery", "Senior Dev", days, dayRate)
        };

        var breakdown = PricingCalculator.Calculate(allocations, discount, contingency, 20.00m, model);

        Assert.Equal(breakdown.NetTotal + breakdown.VatAmount, breakdown.GrossTotal);
    }

    [Fact]
    public void TimeAndMaterials_NonZeroContingency_ThrowsDomainException()
    {
        var allocations = new List<WorkstreamAllocation>
        {
            new("Discovery", "Senior Dev", 10m, 650m)
        };

        var ex = Assert.Throws<DomainException>(() => 
            PricingCalculator.Calculate(allocations, 0m, 15.00m, 20.00m, CommercialModel.TimeAndMaterials));
        
        Assert.Equal(400, ex.StatusCode);
    }

    [Fact]
    public void FixedPrice_InvalidContingency_ThrowsDomainException()
    {
        var allocations = new List<WorkstreamAllocation>
        {
            new("Discovery", "Senior Dev", 10m, 650m)
        };

        var exLow = Assert.Throws<DomainException>(() => 
            PricingCalculator.Calculate(allocations, 0m, 5.00m, 20.00m, CommercialModel.FixedPrice));
        Assert.Equal(400, exLow.StatusCode);

        var exHigh = Assert.Throws<DomainException>(() => 
            PricingCalculator.Calculate(allocations, 0m, 40.00m, 20.00m, CommercialModel.FixedPrice));
        Assert.Equal(400, exHigh.StatusCode);
    }
}
