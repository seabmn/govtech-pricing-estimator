using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Pricing.Infrastructure;

namespace Pricing.Api.Controllers;

[ApiController]
[Route("api/workstreams")]
public class WorkstreamsController : ControllerBase
{
    private readonly EstimatorDbContext _context;

    public WorkstreamsController(EstimatorDbContext context)
    {
        _context = context;
    }

    [HttpGet]
    public async Task<ActionResult<IEnumerable<string>>> GetWorkstreams(CancellationToken cancellationToken)
    {
        try
        {
            var dbWorkstreams = await _context.Workstreams
                .OrderBy(w => w.SortOrder)
                .Select(w => w.Name)
                .ToListAsync(cancellationToken);

            if (dbWorkstreams != null && dbWorkstreams.Count > 0)
            {
                return Ok(dbWorkstreams);
            }
        }
        catch
        {
            // Fallback
        }

        return Ok(new[] { "Discovery", "Alpha", "Beta", "Live" });
    }
}
