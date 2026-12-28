namespace Pricing.Domain.Entities;

public class AuditEntry
{
    public Guid Id { get; set; }
    public Guid EstimateId { get; set; }
    public string ActorPersona { get; set; } = string.Empty;
    public string Action { get; set; } = string.Empty;
    public decimal BeforeGrossTotal { get; set; }
    public decimal AfterGrossTotal { get; set; }
    public string Summary { get; set; } = string.Empty;
    public DateTime TimestampUtc { get; set; }
    public string CorrelationId { get; set; } = string.Empty;
}
