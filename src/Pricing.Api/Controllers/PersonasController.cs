using Microsoft.AspNetCore.Mvc;
using Pricing.Application;

namespace Pricing.Api.Controllers;

[ApiController]
[Route("api/personas")]
public class PersonasController : ControllerBase
{
    private readonly IPersonaService _service;

    public PersonasController(IPersonaService service)
    {
        _service = service;
    }

    [HttpGet]
    public async Task<ActionResult<IEnumerable<PersonaDto>>> GetPersonas(CancellationToken cancellationToken)
    {
        return Ok(await _service.GetPersonasAsync(cancellationToken));
    }
}
