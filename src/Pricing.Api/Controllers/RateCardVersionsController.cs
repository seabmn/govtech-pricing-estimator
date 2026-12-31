using Microsoft.AspNetCore.Mvc;
using Pricing.Application;

namespace Pricing.Api.Controllers;

[ApiController]
[Route("api/rate-card-versions")]
public class RateCardVersionsController : ControllerBase
{
    private readonly IRateCardVersionService _service;

    public RateCardVersionsController(IRateCardVersionService service)
    {
        _service = service;
    }

    [HttpGet]
    public async Task<ActionResult<IEnumerable<RateCardVersionDto>>> GetRateCardVersions(CancellationToken cancellationToken)
    {
        var versions = await _service.GetRateCardVersionsAsync(cancellationToken);
        return Ok(versions);
    }

    [HttpGet("active")]
    public async Task<ActionResult<RateCardVersionDto>> GetActiveRateCardVersion(CancellationToken cancellationToken)
    {
        var version = await _service.GetActiveRateCardVersionAsync(cancellationToken);
        if (version == null)
        {
            return NotFound();
        }
        return Ok(version);
    }

    [HttpPost]
    public async Task<ActionResult<RateCardVersionDto>> PublishRateCardVersion(
        [FromBody] CreateRateCardVersionDto dto,
        [FromHeader(Name = "X-Active-Persona")] string? activePersona,
        CancellationToken cancellationToken)
    {
        if (dto == null)
        {
            return BadRequest();
        }

        var created = await _service.PublishRateCardVersionAsync(dto, activePersona, cancellationToken);
        return CreatedAtAction(nameof(GetRateCardVersions), new { id = created.Id }, created);
    }

    [HttpPut("{id:guid}/rates")]
    public async Task<ActionResult<RateCardVersionDto>> UpdateRates(
        Guid id,
        [FromBody] UpdateRateCardRatesDto dto,
        [FromHeader(Name = "X-Active-Persona")] string? activePersona,
        CancellationToken cancellationToken)
    {
        if (dto?.Rates == null)
        {
            return BadRequest();
        }

        var updated = await _service.UpdateRatesAsync(id, dto.Rates, activePersona, cancellationToken);
        return Ok(updated);
    }

    [HttpPost("{id:guid}/publish")]
    public async Task<ActionResult<RateCardVersionDto>> PublishVersion(
        Guid id,
        [FromHeader(Name = "X-Active-Persona")] string? activePersona,
        CancellationToken cancellationToken)
    {
        var published = await _service.PublishVersionAsync(id, activePersona, cancellationToken);
        return Ok(published);
    }
}
