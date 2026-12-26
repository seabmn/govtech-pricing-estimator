using Microsoft.EntityFrameworkCore;
using System.ComponentModel.DataAnnotations;

namespace Pricing.Infrastructure;

public class RoleRateEntity
{
    public Guid RateCardVersionId { get; set; }
    public RateCardVersionEntity RateCardVersion { get; set; } = null!;

    [MaxLength(100)]
    public string Name { get; set; } = string.Empty;

    [Precision(18, 2)]
    public decimal DayRate { get; set; }

    [MaxLength(50)]
    public string SfiaLevel { get; set; } = string.Empty;

    [MaxLength(500)]
    public string Description { get; set; } = string.Empty;
}
