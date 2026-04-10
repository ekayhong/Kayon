using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Kayon.Api.Services.Dashboard;
using System.Security.Claims;

namespace Kayon.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class DashboardController : ControllerBase
{
    private readonly IDashboardService _dashboardService;

    public DashboardController(IDashboardService dashboardService)
    {
        _dashboardService = dashboardService;
    }

    [HttpGet("stats")]
    public async Task<IActionResult> GetStats([FromQuery] string? agencyId = null)
    {
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrEmpty(userId))
            return Unauthorized();

        var stats = await _dashboardService.GetDashboardStatsAsync(userId, agencyId);
        return Ok(stats);
    }
}
