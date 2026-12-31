namespace Pricing.Infrastructure;

public class PersonaEntity
{
    public string Code { get; set; } = string.Empty;
    public string Name { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public bool CanSave { get; set; }
    public bool CanDelete { get; set; }
    public bool CanEditRateCard { get; set; }
    public bool CanRePrice { get; set; }
    public decimal MaxDiscount { get; set; }
}
