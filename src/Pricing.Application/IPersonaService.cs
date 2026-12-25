namespace Pricing.Application;

public interface IPersonaService
{
    Task<IEnumerable<PersonaDto>> GetPersonasAsync(CancellationToken cancellationToken);
    Task<PersonaDto?> GetPersonaByCodeAsync(string code, CancellationToken cancellationToken);
}

