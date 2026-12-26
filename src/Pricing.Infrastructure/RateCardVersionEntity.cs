using Microsoft.EntityFrameworkCore;
using System.ComponentModel.DataAnnotations;

namespace Pricing.Infrastructure;

public class RateCardVersionEntity
{
    public Guid Id { get; set; }

    [MaxLength(50)]
    public string VersionLabel { get; set; } = "v1.0";

    public DateTime EffectiveFromUtc { get; set; } = DateTime.UtcNow;

    [Precision(18, 2)]
    public decimal DefaultAnnualUpliftPercent { get; set; } = 5.00m;

    public bool IsLocked { get; set; }

    [MaxLength(100)]
    public string CreatedByPersona { get; set; } = "CommercialDirector";

    public ICollection<RoleRateEntity> RoleRates { get; set; } = new List<RoleRateEntity>();
    public ICollection<Estimate> Estimates { get; set; } = new List<Estimate>();
}
