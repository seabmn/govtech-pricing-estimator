using Microsoft.AspNetCore.Mvc;
using Pricing.Application;
using Pricing.Domain;
using Pricing.Domain.Exceptions;

namespace Pricing.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public class EstimatesController : ControllerBase
{
    private readonly IEstimateService _estimateService;
    private readonly IPersonaService _personaService;

    public EstimatesController(IEstimateService estimateService, IPersonaService personaService)
    {
        _estimateService = estimateService;
        _personaService = personaService;
    }

    private async Task AuthorizeAsync(string action, string? activePersona, CancellationToken cancellationToken)
    {
        var personaCode = string.IsNullOrWhiteSpace(activePersona) ? "CommercialDirector" : activePersona;
        var persona = await _personaService.GetPersonaByCodeAsync(personaCode, cancellationToken);
        
        bool authorized = action switch
        {
            "Save" => persona?.CanSave ?? false,
            "Delete" => persona?.CanDelete ?? false,
            "RePrice" => persona?.CanRePrice ?? false,
            _ => true
        };

        if (!authorized)
        {
            throw new DomainException("Unauthorized", 403);
        }
    }

    [HttpGet]
    public async Task<ActionResult<IEnumerable<EstimateDto>>> ListEstimates(CancellationToken cancellationToken)
    {
        var estimates = await _estimateService.ListEstimatesAsync(cancellationToken);
        return Ok(estimates);
    }

    [HttpGet("{id:guid}/audit")]
    public async Task<ActionResult<IEnumerable<AuditEntryDto>>> GetAuditEntries(Guid id, CancellationToken cancellationToken)
    {
        var auditEntries = await _estimateService.GetAuditEntriesAsync(id, cancellationToken);
        return Ok(auditEntries);
    }

    [HttpGet("{id:guid}")]
    public async Task<ActionResult<EstimateDto>> GetEstimateById(Guid id, CancellationToken cancellationToken)
    {
        var estimate = await _estimateService.GetEstimateByIdAsync(id, cancellationToken);
        if (estimate == null)
        {
            return NotFound();
        }
        return Ok(estimate);
    }

    [HttpPost]
    public async Task<ActionResult<EstimateDto>> CreateEstimate([FromBody] CreateEstimateDto dto, [FromHeader(Name = "X-Active-Persona")] string? activePersona, CancellationToken cancellationToken)
    {
        if (dto == null)
        {
            return BadRequest();
        }

        await AuthorizeAsync("Save", activePersona, cancellationToken);

        var created = await _estimateService.CreateEstimateAsync(dto, cancellationToken);
        return CreatedAtAction(nameof(GetEstimateById), new { id = created.Id }, created);
    }

    [HttpPost("preview")]
    public ActionResult<EstimateBreakdown> PreviewEstimate([FromBody] CreateEstimateDto dto)
    {
        if (dto == null)
        {
            return BadRequest();
        }

        var domainAllocations = dto.Allocations.Select(a => new WorkstreamAllocation(
            a.Workstream,
            a.Role,
            a.Days,
            ResolveDayRate(a.DayRate, a.Role),
            RoleRates.GetInternalRate(a.Role)
        ));

        var breakdown = PricingCalculator.Calculate(
            domainAllocations,
            dto.DiscountPercent,
            dto.ContingencyPercent,
            dto.VatPercent,
            dto.Model,
            dto.RiskFactors
        );

        return Ok(breakdown);
    }

    [HttpPut("{id:guid}")]
    public async Task<ActionResult<EstimateDto>> UpdateEstimate(Guid id, [FromBody] UpdateEstimateDto dto, [FromHeader(Name = "X-Active-Persona")] string? activePersona, CancellationToken cancellationToken)
    {
        if (dto == null)
        {
            return BadRequest();
        }

        await AuthorizeAsync("Save", activePersona, cancellationToken);

        var updated = await _estimateService.UpdateEstimateAsync(id, dto, cancellationToken);
        if (updated == null)
        {
            return NotFound();
        }
        return Ok(updated);
    }

    [HttpPut("{id:guid}/allocations")]
    public async Task<ActionResult<EstimateDto>> UpdateAllocations(Guid id, [FromBody] UpdateAllocationsDto dto, [FromHeader(Name = "X-Active-Persona")] string? activePersona, CancellationToken cancellationToken)
    {
        if (dto == null)
        {
            return BadRequest();
        }

        await AuthorizeAsync("Save", activePersona, cancellationToken);

        var updated = await _estimateService.UpdateAllocationsAsync(id, dto, cancellationToken);
        if (updated == null)
        {
            return NotFound();
        }
        return Ok(updated);
    }

    [HttpDelete("{id:guid}")]
    public async Task<IActionResult> DeleteEstimate(Guid id, [FromHeader(Name = "X-Active-Persona")] string? activePersona, CancellationToken cancellationToken)
    {
        await AuthorizeAsync("Delete", activePersona, cancellationToken);

        var deleted = await _estimateService.DeleteEstimateAsync(id, cancellationToken);
        if (!deleted)
        {
            return NotFound();
        }
        return NoContent();
    }

    [HttpPost("{id:guid}/reprice-latest")]
    public async Task<ActionResult<EstimateDto>> RepriceLatest(Guid id, [FromHeader(Name = "X-Active-Persona")] string? activePersona, CancellationToken cancellationToken)
    {
        await AuthorizeAsync("RePrice", activePersona, cancellationToken);

        var updated = await _estimateService.RepriceLatestAsync(id, activePersona, cancellationToken);
        if (updated == null)
        {
            return NotFound();
        }
        return Ok(updated);
    }

    private static decimal ResolveDayRate(decimal inputRate, string role)
    {
        if (inputRate > 0)
        {
            return inputRate;
        }
        return RoleRates.TryGetRate(role, out var rate) ? rate : 500m;
    }
}
