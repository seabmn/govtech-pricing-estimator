using Microsoft.AspNetCore.Mvc;
using Pricing.Domain;

namespace Pricing.Api.Controllers;

[ApiController]
[Route("api/roles")]
public class RolesController : ControllerBase
{
    [HttpGet]
    public ActionResult<IReadOnlyDictionary<string, decimal>> GetRoles()
    {
        return Ok(RoleRates.All);
    }
}
