namespace Pricing.Domain;

using Pricing.Domain.Exceptions;

public static class PricingCalculator
{
    public const decimal DefaultContingencyPercent = 15.00m;
    public const decimal DefaultVatPercent = 20.00m;

    public static decimal Round(decimal value)
    {
        return Math.Round(value, 2, MidpointRounding.AwayFromZero);
    }

    public static decimal CalculateSubtotal(IEnumerable<WorkstreamAllocation> allocations)
    {
        ArgumentNullException.ThrowIfNull(allocations);
        return Round(allocations.Sum(a => a.Days * a.DayRate));
    }

    public static EstimateBreakdown Calculate(
        decimal subtotal,
        decimal discountPercent = 0m,
        decimal contingencyPercent = DefaultContingencyPercent,
        decimal vatPercent = DefaultVatPercent,
        CommercialModel commercialModel = CommercialModel.FixedPrice,
        IEnumerable<string>? riskFactors = null)
    {
        if (commercialModel == CommercialModel.TimeAndMaterials && contingencyPercent != 0m)
        {
            throw new DomainException("Time & Materials commercial model locks contingency to 0.00%.", 400);
        }
        else if (commercialModel == CommercialModel.FixedPrice && (contingencyPercent < 10.00m || contingencyPercent > 35.00m))
        {
            throw new DomainException("Fixed Price commercial model requires delivery risk contingency between 10.00% and 35.00%.", 400);
        }

        var roundedSubtotal = Round(subtotal);
        var contingencyAmount = Round(roundedSubtotal * (contingencyPercent / 100m));
        var subtotalWithContingency = roundedSubtotal + contingencyAmount;
        var discountAmount = Round(subtotalWithContingency * (discountPercent / 100m));
        var discountedSubtotal = subtotalWithContingency - discountAmount;
        var netTotal = discountedSubtotal;
        var vatAmount = Round(netTotal * (vatPercent / 100m));
        var grossTotal = netTotal + vatAmount;

        return new EstimateBreakdown(
            model: commercialModel,
            subtotal: roundedSubtotal,
            discountPercent: discountPercent,
            discountAmount: discountAmount,
            discountedSubtotal: discountedSubtotal,
            contingencyPercent: contingencyPercent,
            contingencyAmount: contingencyAmount,
            netTotal: netTotal,
            vatPercent: vatPercent,
            vatAmount: vatAmount,
            grossTotal: grossTotal,
            totalInternalCost: 0m,
            grossMarginAmount: 0m,
            grossMarginPercent: 0m,
            allocations: null,
            riskFactors: riskFactors);
    }

    public static EstimateBreakdown Calculate(
        IEnumerable<WorkstreamAllocation> allocations,
        decimal discountPercent = 0m,
        decimal contingencyPercent = DefaultContingencyPercent,
        decimal vatPercent = DefaultVatPercent,
        CommercialModel commercialModel = CommercialModel.FixedPrice,
        IEnumerable<string>? riskFactors = null)
    {
        ArgumentNullException.ThrowIfNull(allocations);

        var allocationList = allocations.ToList();
        var subtotal = CalculateSubtotal(allocationList);
        var totalInternalCost = Round(allocationList.Sum(a => a.TotalInternalCost));

        var breakdown = Calculate(subtotal, discountPercent, contingencyPercent, vatPercent, commercialModel, riskFactors);
        
        var grossMarginAmount = breakdown.NetTotal - totalInternalCost;
        var grossMarginPercent = breakdown.NetTotal > 0 ? Round((grossMarginAmount / breakdown.NetTotal) * 100) : 0m;

        return breakdown with { 
            Allocations = allocationList,
            TotalInternalCost = totalInternalCost,
            GrossMarginAmount = grossMarginAmount,
            GrossMarginPercent = grossMarginPercent
        };
    }
}
