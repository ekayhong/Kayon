using Kayon.Billing.Api.DTOs;
using Kayon.Billing.Api.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Kayon.Billing.Api.Controllers;

[Authorize]
[ApiController]
[Route("donation/entitlements")]
public class EntitlementsController : ControllerBase
{
    private readonly EntitlementService _entitlementService;

    public EntitlementsController(EntitlementService entitlementService)
    {
        _entitlementService = entitlementService;
    }

    [HttpGet("{customerId}")]
    public async Task<IActionResult> GetByCustomerId(string customerId)
    {
        var entitlements = await _entitlementService.GetByCustomerIdAsync(customerId);
        return Ok(entitlements);
    }

    [HttpPost]
    public async Task<IActionResult> Create(CreateEntitlementRequest request)
    {
        if (string.IsNullOrWhiteSpace(request.CustomerId) || string.IsNullOrWhiteSpace(request.Feature))
        {
            return BadRequest("CustomerId and feature are required.");
        }

        var entitlement = await _entitlementService.CreateAsync(request);
        return Ok(entitlement);
    }

    [HttpPatch("{id}")]
    public async Task<IActionResult> Update(string id, UpdateEntitlementRequest request)
    {
        var entitlement = await _entitlementService.UpdateAsync(id, request);
        return entitlement is null ? NotFound() : Ok(entitlement);
    }
}
