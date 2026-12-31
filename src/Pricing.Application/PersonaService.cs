namespace Pricing.Application;

public class PersonaService : IPersonaService
{
    private readonly IPersonaRepository _repository;

    public PersonaService(IPersonaRepository repository)
    {
        _repository = repository;
    }

    public async Task<IEnumerable<PersonaDto>> GetPersonasAsync(CancellationToken cancellationToken)
    {
        try
        {
            await _repository.EnsureCreatedAsync(cancellationToken);
            var personas = await _repository.GetAllAsync(cancellationToken);
            return personas.Any() ? personas.Select(MapToDto) : GetDefaultPersonas();
        }
        catch
        {
            return GetDefaultPersonas();
        }
    }

    public async Task<PersonaDto?> GetPersonaByCodeAsync(string code, CancellationToken cancellationToken)
    {
        var personas = await GetPersonasAsync(cancellationToken);
        return personas.FirstOrDefault(p => p.Code == code);
    }

    private static PersonaDto MapToDto(PersonaDataModel model) => new PersonaDto

    {
        Code = model.Code,
        Name = model.Name,
        Description = model.Description,
        CanSave = model.CanSave,
        CanDelete = model.CanDelete,
        CanEditRateCard = model.CanEditRateCard,
        CanRePrice = model.CanRePrice,
        MaxDiscount = model.MaxDiscount
    };

    private static IEnumerable<PersonaDto> GetDefaultPersonas() => new[]
    {
        new PersonaDto { Code = "BidViewer", Name = "Bid Reviewer", Description = "Read-only access: browse estimates and rate card, inspect estimates, cannot save/delete or edit discounts.", CanSave = false, CanDelete = false, CanEditRateCard = false, CanRePrice = false, MaxDiscount = 0m },
        new PersonaDto { Code = "DeliveryManager", Name = "Delivery Manager", Description = "Can build, save, and edit allocations up to 10% max discount.", CanSave = true, CanDelete = false, CanEditRateCard = false, CanRePrice = true, MaxDiscount = 10m },
        new PersonaDto { Code = "CommercialDirector", Name = "Commercial Director", Description = "Full access: unrestricted discount %, delete saved estimates, and edit day rates on rate card.", CanSave = true, CanDelete = true, CanEditRateCard = true, CanRePrice = true, MaxDiscount = 100m }
    };
}
