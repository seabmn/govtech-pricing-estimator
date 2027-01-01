namespace Pricing.Domain;

public record EstimateBreakdown
{
    public decimal Subtotal { get; init; }
    public decimal DiscountPercent { get; init; }
    public decimal DiscountAmount { get; init; }
    public decimal DiscountedSubtotal { get; init; }
    public decimal ContingencyPercent { get; init; }
    public decimal ContingencyAmount { get; init; }
    public decimal NetTotal { get; init; }
    public decimal VatPercent { get; init; }
    public decimal VatAmount { get; init; }
    public decimal GrossTotal { get; init; }
    public decimal TotalInternalCost { get; init; }
    public decimal GrossMarginAmount { get; init; }
    public decimal GrossMarginPercent { get; init; }
    public IReadOnlyList<WorkstreamAllocation> Allocations { get; init; } = Array.Empty<WorkstreamAllocation>();

    public EstimateBreakdown()
    {
    }

    public EstimateBreakdown(
        decimal subtotal,
        decimal discountPercent,
        decimal discountAmount,
        decimal discountedSubtotal,
        decimal contingencyPercent,
        decimal contingencyAmount,
        decimal netTotal,
        decimal vatPercent,
        decimal vatAmount,
        decimal grossTotal,
        decimal totalInternalCost,
        decimal grossMarginAmount,
        decimal grossMarginPercent,
        IReadOnlyList<WorkstreamAllocation>? allocations = null)
    {
        Subtotal = subtotal;
        DiscountPercent = discountPercent;
        DiscountAmount = discountAmount;
        DiscountedSubtotal = discountedSubtotal;
        ContingencyPercent = contingencyPercent;
        ContingencyAmount = contingencyAmount;
        NetTotal = netTotal;
        VatPercent = vatPercent;
        VatAmount = vatAmount;
        GrossTotal = grossTotal;
        TotalInternalCost = totalInternalCost;
        GrossMarginAmount = grossMarginAmount;
        GrossMarginPercent = grossMarginPercent;
        Allocations = allocations ?? Array.Empty<WorkstreamAllocation>();
    }
}
