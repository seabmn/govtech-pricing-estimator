namespace Pricing.Domain;

public record WorkstreamAllocation
{
    public string Workstream { get; set; } = string.Empty;
    public string Role { get; set; } = string.Empty;
    public decimal Days { get; set; }
    public decimal DayRate { get; set; }

    public decimal TotalCost => Math.Round(Days * DayRate, 2, MidpointRounding.AwayFromZero);
    public decimal Subtotal => TotalCost;

    public WorkstreamAllocation()
    {
    }

    public WorkstreamAllocation(string workstream, string role, decimal days, decimal dayRate)
    {
        Workstream = workstream;
        Role = role;
        Days = days;
        DayRate = dayRate;
    }

    public WorkstreamAllocation(string workstream, string role, decimal days)
        : this(workstream, role, days, RoleRates.TryGetRate(role, out var rate) ? rate : 0m)
    {
    }
}
