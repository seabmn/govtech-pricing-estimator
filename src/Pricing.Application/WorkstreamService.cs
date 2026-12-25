namespace Pricing.Application;

public class WorkstreamService : IWorkstreamService
{
    private readonly IWorkstreamRepository _repository;

    public WorkstreamService(IWorkstreamRepository repository)
    {
        _repository = repository;
    }

    public async Task<IEnumerable<string>> GetWorkstreamsAsync(CancellationToken cancellationToken)
    {
        try
        {
            var workstreams = await _repository.GetAllAsync(cancellationToken);
            return workstreams.Any() ? workstreams.OrderBy(w => w.SortOrder).Select(w => w.Name) : new[] { "Discovery", "Alpha", "Beta", "Live" };
        }
        catch
        {
            return new[] { "Discovery", "Alpha", "Beta", "Live" };
        }
    }
}
