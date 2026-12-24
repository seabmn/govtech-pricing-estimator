namespace Pricing.Application;

public class UpdateEstimateDto
{
    public string Title { get; set; } = string.Empty;
    public decimal DiscountPercent { get; set; } = 0m;
    public decimal ContingencyPercent { get; set; } = 15.00m;
    public decimal VatPercent { get; set; } = 20.00m;
    public List<WorkstreamAllocationDto> Allocations { get; set; } = new();
}
