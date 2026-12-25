using Microsoft.AspNetCore.Mvc;
using Pricing.Application;

namespace Pricing.Api.Controllers;

[ApiController]
[Route("api/workstreams")]
public class WorkstreamsController : ControllerBase
{
    private readonly IWorkstreamService _service;

    public WorkstreamsController(IWorkstreamService service)
    {
        _service = service;
    }

    [HttpGet]
    public async Task<ActionResult<IEnumerable<string>>> GetWorkstreams(CancellationToken cancellationToken)
    {
        return Ok(await _service.GetWorkstreamsAsync(cancellationToken));
    }
}
