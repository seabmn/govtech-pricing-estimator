using Pricing.Domain;

namespace Pricing.Application;

public class EstimateDataModel
{
    public Guid Id { get; set; }
    public string Title { get; set; } = string.Empty;
    public CommercialModel Model { get; set; } = CommercialModel.FixedPrice;
    public List<string> RiskFactors { get; set; } = new();
    public decimal Subtotal { get; set; }
    public decimal DiscountPercent { get; set; }
    public decimal DiscountAmount { get; set; }
    public decimal DiscountedSubtotal { get; set; }
    public decimal ContingencyPercent { get; set; }
    public decimal ContingencyAmount { get; set; }
    public decimal NetTotal { get; set; }
    public decimal VatPercent { get; set; }
    public decimal VatAmount { get; set; }
    public decimal GrossTotal { get; set; }
    public DateTime CreatedAt { get; set; }
    public DateTime? UpdatedAt { get; set; }
    public Guid RateCardVersionId { get; set; }
    public string RateCardVersionLabel { get; set; } = "v1.0";
    public bool IsLocked { get; set; }
    public List<EstimateAllocationDataModel> Allocations { get; set; } = new();
}

public class EstimateAllocationDataModel
{
    public Guid Id { get; set; }
    public string Workstream { get; set; } = string.Empty;
    public string Role { get; set; } = string.Empty;
    public decimal Days { get; set; }
    public decimal DayRate { get; set; }
    public decimal TotalCost { get; set; }
}
