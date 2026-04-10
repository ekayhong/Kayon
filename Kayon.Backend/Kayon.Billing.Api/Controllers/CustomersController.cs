using Kayon.Billing.Api.DTOs;
using Kayon.Billing.Api.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Kayon.Billing.Api.Controllers;

[Authorize]
[ApiController]
[Route("donation/customers")]
public class CustomersController : ControllerBase
{
    private readonly CustomerService _customerService;
    private readonly StripeService _stripeService;

    public CustomersController(CustomerService customerService, StripeService stripeService)
    {
        _customerService = customerService;
        _stripeService = stripeService;
    }

    [HttpGet("{id}")]
    public async Task<IActionResult> GetById(string id)
    {
        var customer = await _customerService.GetByIdAsync(id);
        return customer is null ? NotFound() : Ok(customer);
    }

    [HttpGet("by-external")]
    public async Task<IActionResult> GetByExternal([FromQuery] string tenantId, [FromQuery] string externalUserId)
    {
        if (string.IsNullOrWhiteSpace(tenantId) || string.IsNullOrWhiteSpace(externalUserId))
        {
            return BadRequest("tenantId and externalUserId are required.");
        }

        var customer = await _customerService.GetByExternalUserAsync(tenantId, externalUserId);
        return customer is null ? NotFound() : Ok(customer);
    }

    [HttpPost]
    public async Task<IActionResult> Create(CreateCustomerRequest request)
    {
        if (string.IsNullOrWhiteSpace(request.TenantId) || string.IsNullOrWhiteSpace(request.ExternalUserId))
        {
            return BadRequest("TenantId and externalUserId are required.");
        }

        var providerCustomerId = request.CreateStripeCustomer
            ? await _stripeService.CreateCustomerAsync(request.Email, request.ExternalUserId)
            : null;

        var customer = await _customerService.CreateAsync(request, providerCustomerId);
        return CreatedAtAction(nameof(GetById), new { id = customer.Id }, customer);
    }
}
