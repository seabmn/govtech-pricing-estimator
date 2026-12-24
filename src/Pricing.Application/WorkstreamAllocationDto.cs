namespace Pricing.Application;

public class WorkstreamAllocationDto
{
    public string Workstream { get; set; } = string.Empty;
    public string Role { get; set; } = string.Empty;
    public decimal Days { get; set; }
    public decimal DayRate { get; set; }
    public decimal TotalCost { get; set; }
}
