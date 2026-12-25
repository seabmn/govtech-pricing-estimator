using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Pricing.Domain;
using Pricing.Infrastructure;

namespace Pricing.Api.Controllers;

[ApiController]
[Route("api/roles")]
public class RolesController : ControllerBase
{
    private readonly EstimatorDbContext _context;

    public RolesController(EstimatorDbContext context)
    {
        _context = context;
    }

    [HttpGet]
    public async Task<ActionResult<IReadOnlyDictionary<string, decimal>>> GetRoles(CancellationToken cancellationToken)
    {
        try
        {
            var dbRoles = await _context.RoleRates
                .ToDictionaryAsync(r => r.Name, r => r.DayRate, StringComparer.OrdinalIgnoreCase, cancellationToken);

            if (dbRoles != null && dbRoles.Count > 0)
            {
                return Ok(dbRoles);
            }
        }
        catch
        {
            // Fallback to domain constants if DB is unreachable
        }

        return Ok(RoleRates.All);
    }
}
