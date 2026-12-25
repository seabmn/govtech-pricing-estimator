namespace Pricing.Application;

public interface IRoleService
{
    Task<IReadOnlyDictionary<string, decimal>> GetRolesAsync(CancellationToken cancellationToken);
}
