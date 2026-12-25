namespace Pricing.Application;

public interface IPersonaRepository
{
    Task<IEnumerable<PersonaDataModel>> GetAllAsync(CancellationToken cancellationToken);
    Task<bool> EnsureCreatedAsync(CancellationToken cancellationToken);
}
