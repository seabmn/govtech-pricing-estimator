namespace Pricing.Application;

public interface IRoleRepository
{
    Task<IDictionary<string, decimal>> GetAllAsync(CancellationToken cancellationToken);
}
