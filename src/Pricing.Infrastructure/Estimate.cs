using System.ComponentModel.DataAnnotations;
using Microsoft.EntityFrameworkCore;
using Pricing.Domain;

namespace Pricing.Infrastructure;

[Index(nameof(CreatedAt))]
public class Estimate
{
    public Guid Id { get; set; }

    [Timestamp]
    public byte[] RowVersion { get; set; } = new byte[8];

    public string Title { get; set; } = string.Empty;

    public CommercialModel Model { get; set; } = CommercialModel.FixedPrice;

    public List<string> RiskFactors { get; set; } = new();

    [Precision(18, 2)]
    public decimal Subtotal { get; set; }

    [Precision(18, 2)]
    public decimal DiscountPercent { get; set; }

    [Precision(18, 2)]
    public decimal DiscountAmount { get; set; }

    [Precision(18, 2)]
    public decimal DiscountedSubtotal { get; set; }

    [Precision(18, 2)]
    public decimal ContingencyPercent { get; set; }

    [Precision(18, 2)]
    public decimal ContingencyAmount { get; set; }

    [Precision(18, 2)]
    public decimal NetTotal { get; set; }

    [Precision(18, 2)]
    public decimal VatPercent { get; set; }

    [Precision(18, 2)]
    public decimal VatAmount { get; set; }

    [Precision(18, 2)]
    public decimal GrossTotal { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime? UpdatedAt { get; set; }

    public Guid? RateCardVersionId { get; set; }
    public RateCardVersionEntity? RateCardVersion { get; set; }
    public bool IsLocked { get; set; }

    public ICollection<EstimateAllocation> Allocations { get; set; } = new List<EstimateAllocation>();
}
