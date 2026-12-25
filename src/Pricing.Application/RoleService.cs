using Pricing.Domain;

namespace Pricing.Application;

public class RoleService : IRoleService
{
    private readonly IRoleRepository _repository;

    public RoleService(IRoleRepository repository)
    {
        _repository = repository;
    }

    public async Task<IReadOnlyDictionary<string, decimal>> GetRolesAsync(CancellationToken cancellationToken)
    {
        try
        {
            var roles = await _repository.GetAllAsync(cancellationToken);
            return roles.Count > 0 ? roles.ToDictionary(k => k.Key, v => v.Value) : RoleRates.All;
        }
        catch
        {
            return RoleRates.All;
        }
    }
}
