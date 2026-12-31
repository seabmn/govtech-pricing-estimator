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

    public async Task<RateCardVersionDto> UpdateRatesAsync(Guid id, Dictionary<string, decimal> rates, string? activePersona, CancellationToken cancellationToken)
    {
        var personaCode = string.IsNullOrWhiteSpace(activePersona) ? "CommercialDirector" : activePersona;
        var personas = await _personaRepository.GetAllAsync(cancellationToken);
        var persona = personas.FirstOrDefault(p => p.Code.Equals(personaCode, StringComparison.OrdinalIgnoreCase));

        if (persona == null || !persona.CanEditRateCard)
        {
            throw new DomainException("Unauthorized: Only Commercial Director can edit rate card rates.", 403);
        }

        if (rates == null || rates.Count == 0 || rates.Values.Any(v => v < 0))
        {
            throw new DomainException("Invalid rate card rates.", 400);
        }

        var version = await _repository.GetByIdAsync(id, cancellationToken);
        if (version == null)
        {
            throw new DomainException("Rate card version not found.", 404);
        }
        if (version.IsLocked)
        {
            throw new DomainException("Rate card version is locked and immutable.", 409);
        }

        return await _repository.UpdateRatesAsync(id, rates, cancellationToken);
    }

    public async Task<RateCardVersionDto> PublishVersionAsync(Guid id, string? activePersona, CancellationToken cancellationToken)
    {
        var personaCode = string.IsNullOrWhiteSpace(activePersona) ? "CommercialDirector" : activePersona;
        var personas = await _personaRepository.GetAllAsync(cancellationToken);
        var persona = personas.FirstOrDefault(p => p.Code.Equals(personaCode, StringComparison.OrdinalIgnoreCase));

        if (persona == null || !persona.CanEditRateCard)
        {
            throw new DomainException("Unauthorized: Only Commercial Director can publish/lock rate card versions.", 403);
        }

        var version = await _repository.GetByIdAsync(id, cancellationToken);
        if (version == null)
        {
            throw new DomainException("Rate card version not found.", 404);
        }

        if (version.Rates == null || version.Rates.Count == 0 || version.Rates.Values.Any(v => v <= 0))
        {
            throw new DomainException("Cannot publish rate card with missing or invalid role rates.", 400);
        }

        return await _repository.PublishVersionAsync(id, cancellationToken);
    }
}
