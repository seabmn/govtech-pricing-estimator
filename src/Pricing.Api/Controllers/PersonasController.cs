using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Pricing.Infrastructure;

namespace Pricing.Api.Controllers;

[ApiController]
[Route("api/personas")]
public class PersonasController : ControllerBase
{
    private readonly EstimatorDbContext _context;

    public PersonasController(EstimatorDbContext context)
    {
        _context = context;
    }

    [HttpGet]
    public async Task<ActionResult<IEnumerable<PersonaEntity>>> GetPersonas(CancellationToken cancellationToken)
    {
        try
        {
            if (await _context.Database.EnsureCreatedAsync(cancellationToken))
            {
                // Database created
            }
            var personas = await _context.Personas.ToListAsync(cancellationToken);
            if (personas.Count == 0)
            {
                return Ok(GetDefaultPersonas());
            }
            return Ok(personas);
        }
        catch
        {
            return Ok(GetDefaultPersonas());
        }
    }

    private static IEnumerable<PersonaEntity> GetDefaultPersonas() => new[]
    {
        new PersonaEntity { Code = "BidViewer", Name = "Bid Reviewer", Description = "Read-only access: browse estimates and rate card, inspect estimates, cannot save/delete or edit discounts.", CanSave = false, CanDelete = false, CanEditRateCard = false, MaxDiscount = 0m },
        new PersonaEntity { Code = "DeliveryManager", Name = "Delivery Manager", Description = "Can build, save, and edit allocations up to 10% max discount.", CanSave = true, CanDelete = false, CanEditRateCard = false, MaxDiscount = 10m },
        new PersonaEntity { Code = "CommercialDirector", Name = "Commercial Director", Description = "Full access: unrestricted discount %, delete saved estimates, and edit day rates on rate card.", CanSave = true, CanDelete = true, CanEditRateCard = true, MaxDiscount = 100m }
    };
}
