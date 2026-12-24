using Microsoft.AspNetCore.Mvc;
using Pricing.Application;

namespace Pricing.Api.Controllers;

[ApiController]
[Route("api/estimates")]
public class EstimatesController : ControllerBase
{
    private readonly IEstimateService _estimateService;

    public EstimatesController(IEstimateService estimateService)
    {
        _estimateService = estimateService;
    }

    [HttpGet]
    public async Task<ActionResult<IEnumerable<EstimateDto>>> ListEstimates(CancellationToken cancellationToken)
    {
        var estimates = await _estimateService.ListEstimatesAsync(cancellationToken);
        return Ok(estimates);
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
    public async Task<ActionResult<EstimateDto>> CreateEstimate([FromBody] CreateEstimateDto dto, CancellationToken cancellationToken)
    {
        if (dto == null)
        {
            return BadRequest();
        }

        var created = await _estimateService.CreateEstimateAsync(dto, cancellationToken);
        return CreatedAtAction(nameof(GetEstimateById), new { id = created.Id }, created);
    }

    [HttpPut("{id:guid}")]
    public async Task<ActionResult<EstimateDto>> UpdateEstimate(Guid id, [FromBody] UpdateEstimateDto dto, CancellationToken cancellationToken)
    {
        if (dto == null)
        {
            return BadRequest();
        }

        var updated = await _estimateService.UpdateEstimateAsync(id, dto, cancellationToken);
        if (updated == null)
        {
            return NotFound();
        }
        return Ok(updated);
    }

    [HttpPut("{id:guid}/allocations")]
    public async Task<ActionResult<EstimateDto>> UpdateAllocations(Guid id, [FromBody] UpdateAllocationsDto dto, CancellationToken cancellationToken)
    {
        if (dto == null)
        {
            return BadRequest();
        }

        var updated = await _estimateService.UpdateAllocationsAsync(id, dto, cancellationToken);
        if (updated == null)
        {
            return NotFound();
        }
        return Ok(updated);
    }

    [HttpDelete("{id:guid}")]
    public async Task<IActionResult> DeleteEstimate(Guid id, CancellationToken cancellationToken)
    {
        var deleted = await _estimateService.DeleteEstimateAsync(id, cancellationToken);
        if (!deleted)
        {
            return NotFound();
        }
        return NoContent();
    }
}
