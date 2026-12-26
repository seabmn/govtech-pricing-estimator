using Pricing.Domain;
using Pricing.Domain.Exceptions;

namespace Pricing.Application;

public class RateCardVersionService : IRateCardVersionService
{
    private readonly IRateCardVersionRepository _repository;
    private readonly IPersonaRepository _personaRepository;

    public RateCardVersionService(IRateCardVersionRepository repository, IPersonaRepository personaRepository)
    {
        _repository = repository;
        _personaRepository = personaRepository;
    }

    public async Task<IEnumerable<RateCardVersionDto>> GetRateCardVersionsAsync(CancellationToken cancellationToken)
    {
        return await _repository.GetAllAsync(cancellationToken);
    }

    public async Task<RateCardVersionDto?> GetActiveRateCardVersionAsync(CancellationToken cancellationToken)
    {
        return await _repository.GetActiveLatestAsync(cancellationToken);
    }

    public async Task<RateCardVersionDto> PublishRateCardVersionAsync(CreateRateCardVersionDto dto, string? activePersona, CancellationToken cancellationToken)
    {
        ArgumentNullException.ThrowIfNull(dto);
        var personaCode = string.IsNullOrWhiteSpace(activePersona) ? "CommercialDirector" : activePersona;
        var personas = await _personaRepository.GetAllAsync(cancellationToken);
        var persona = personas.FirstOrDefault(p => p.Code.Equals(personaCode, StringComparison.OrdinalIgnoreCase));

        if (persona == null || !persona.CanEditRateCard)
        {
            throw new DomainException("Unauthorized: Only Commercial Director can publish a new Rate Card Version.", 403);
        }

        return await _repository.CreateAsync(dto, personaCode, cancellationToken);
    }
}
