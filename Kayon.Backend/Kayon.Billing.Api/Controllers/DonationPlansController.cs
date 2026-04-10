using Kayon.Billing.Api.DTOs;
using Kayon.Billing.Api.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Kayon.Billing.Api.Controllers;

[ApiController]
[Route("donation/plans")]
public class DonationPlansController : ControllerBase
{
    private readonly PlanService _planService;

    public DonationPlansController(PlanService planService)
    {
        _planService = planService;
    }

    [AllowAnonymous]
    [HttpGet]
    public async Task<IActionResult> GetAll()
    {
        var plans = await _planService.GetAllAsync();
        return Ok(plans);
    }

    [AllowAnonymous]
    [HttpGet("{id}")]
    public async Task<IActionResult> GetById(string id)
    {
        var plan = await _planService.GetByIdAsync(id);
        return plan is null ? NotFound() : Ok(plan);
    }

    [Authorize]
    [HttpPost]
    public async Task<IActionResult> Create(CreatePlanRequest request)
    {
        if (string.IsNullOrWhiteSpace(request.Code) || string.IsNullOrWhiteSpace(request.Name))
        {
            return BadRequest("Code and name are required.");
        }

        var plan = await _planService.CreateAsync(request);
        return CreatedAtAction(nameof(GetById), new { id = plan.Id }, plan);
    }

    [Authorize]
    [HttpPatch("{id}/status")]
    public async Task<IActionResult> UpdateStatus(string id, UpdatePlanStatusRequest request)
    {
        var plan = await _planService.UpdateStatusAsync(id, request.Active);
        return plan is null ? NotFound() : Ok(plan);
    }
}
