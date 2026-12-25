namespace Pricing.Application;

public interface IWorkstreamRepository
{
    Task<IEnumerable<WorkstreamDataModel>> GetAllAsync(CancellationToken cancellationToken);
}
