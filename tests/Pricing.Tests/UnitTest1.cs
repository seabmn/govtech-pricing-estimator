using Xunit;
using Pricing.Domain;

namespace Pricing.Tests;

public class UnitTest1
{
    [Theory]
    [InlineData(12000.00, 10.00, 1380.00, 12420.00, 15.00, 1800.00, 12420.00, 20.00, 2484.00, 14904.00)]
    [InlineData(8500.00, 15.00, 1466.25, 8308.75, 15.00, 1275.00, 8308.75, 20.00, 1661.75, 9970.50)]
    [InlineData(25000.00, 5.00, 1437.50, 27312.50, 15.00, 3750.00, 27312.50, 20.00, 5462.50, 32775.00)]
    [InlineData(42000.00, 20.00, 9660.00, 38640.00, 15.00, 6300.00, 38640.00, 20.00, 7728.00, 46368.00)]
    [InlineData(15000.00, 7.50, 1293.75, 15956.25, 15.00, 2250.00, 15956.25, 20.00, 3191.25, 19147.50)]
    public void Calculate_GoldenTestCases_AssertAllProperties(
        decimal subtotal,
        decimal discountPercent,
        decimal expectedDiscountAmount,
        decimal expectedDiscountedSubtotal,
        decimal contingencyPercent,
        decimal expectedContingencyAmount,
        decimal expectedNetTotal,
        decimal vatPercent,
        decimal expectedVatAmount,
        decimal expectedGrossTotal)
    {
        var breakdown = PricingCalculator.Calculate(subtotal, discountPercent, contingencyPercent, vatPercent);

        Assert.Equal(subtotal, breakdown.Subtotal);
        Assert.Equal(discountPercent, breakdown.DiscountPercent);
        Assert.Equal(expectedDiscountAmount, breakdown.DiscountAmount);
        Assert.Equal(expectedDiscountedSubtotal, breakdown.DiscountedSubtotal);
        Assert.Equal(contingencyPercent, breakdown.ContingencyPercent);
        Assert.Equal(expectedContingencyAmount, breakdown.ContingencyAmount);
        Assert.Equal(expectedNetTotal, breakdown.NetTotal);
        Assert.Equal(vatPercent, breakdown.VatPercent);
        Assert.Equal(expectedVatAmount, breakdown.VatAmount);
        Assert.Equal(expectedGrossTotal, breakdown.GrossTotal);
        Assert.NotNull(breakdown.Allocations);
    }

    [Fact]
    public void Calculate_WithWorkstreamAllocations_CalculatesSubtotalAndAllocations()
    {
        var allocations = new List<WorkstreamAllocation>
        {
            new("Discovery", "Senior Dev", 10m, 650m),
            new("Alpha", "Junior Dev", 5m, 450m)
        };

        var breakdown = PricingCalculator.Calculate(allocations, discountPercent: 10m);

        Assert.Equal(8750.00m, breakdown.Subtotal);
        Assert.Equal(10.00m, breakdown.DiscountPercent);
        Assert.Equal(1006.25m, breakdown.DiscountAmount);
        Assert.Equal(9056.25m, breakdown.DiscountedSubtotal);
        Assert.Equal(2, breakdown.Allocations.Count);
        Assert.Equal("Discovery", breakdown.Allocations[0].Workstream);
        Assert.Equal(6500.00m, breakdown.Allocations[0].TotalCost);
    }
}
