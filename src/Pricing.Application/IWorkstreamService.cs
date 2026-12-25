namespace Pricing.Application;

public interface IWorkstreamService
{
    Task<IEnumerable<string>> GetWorkstreamsAsync(CancellationToken cancellationToken);
}
