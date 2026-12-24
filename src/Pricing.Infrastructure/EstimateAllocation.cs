using Microsoft.EntityFrameworkCore;

namespace Pricing.Infrastructure;

public class EstimateAllocation
{
    public Guid Id { get; set; }

    public Guid EstimateId { get; set; }

    public Estimate Estimate { get; set; } = null!;

    public string Workstream { get; set; } = string.Empty;

    public string Role { get; set; } = string.Empty;

    [Precision(18, 2)]
    public decimal Days { get; set; }

    [Precision(18, 2)]
    public decimal DayRate { get; set; }

    [Precision(18, 2)]
    public decimal TotalCost { get; set; }
}
