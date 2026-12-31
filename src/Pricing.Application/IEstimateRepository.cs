namespace Pricing.Application;

public interface IEstimateRepository
{
    Task<IEnumerable<EstimateDataModel>> GetAllAsync(CancellationToken cancellationToken = default);
    Task<EstimateDataModel?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default);
    Task<Guid> CreateAsync(EstimateDataModel estimate, CancellationToken cancellationToken = default);
    Task UpdateAsync(EstimateDataModel estimate, CancellationToken cancellationToken = default);
    Task<bool> DeleteAsync(Guid id, CancellationToken cancellationToken = default);
    Task<bool> TitleExistsAsync(string title, Guid? excludeId, CancellationToken cancellationToken = default);
}
    
public interface IEstimateService
{
    Task<IEnumerable<EstimateDto>> ListEstimatesAsync(CancellationToken cancellationToken = default);
    Task<EstimateDto?> GetEstimateByIdAsync(Guid id, CancellationToken cancellationToken = default);
    Task<EstimateDto> CreateEstimateAsync(CreateEstimateDto dto, CancellationToken cancellationToken = default);
    Task<EstimateDto?> UpdateEstimateAsync(Guid id, UpdateEstimateDto dto, CancellationToken cancellationToken = default);
    Task<EstimateDto?> UpdateAllocationsAsync(Guid id, UpdateAllocationsDto dto, CancellationToken cancellationToken = default);
    Task<bool> DeleteEstimateAsync(Guid id, CancellationToken cancellationToken = default);
    Task<IEnumerable<AuditEntryDto>> GetAuditEntriesAsync(Guid estimateId, CancellationToken cancellationToken = default);
    Task<EstimateDto?> RepriceLatestAsync(Guid id, string? activePersona, CancellationToken cancellationToken = default);
}
