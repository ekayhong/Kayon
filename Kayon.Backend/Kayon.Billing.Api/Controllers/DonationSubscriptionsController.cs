using Kayon.Billing.Api.DTOs;
using Kayon.Billing.Api.Models;
using Kayon.Billing.Api.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Kayon.Billing.Api.Controllers;

[ApiController]
[Route("donation/subscriptions")]
public class DonationSubscriptionsController : ControllerBase
{
    private readonly SubscriptionService _subscriptionService;

    public DonationSubscriptionsController(SubscriptionService subscriptionService)
    {
        _subscriptionService = subscriptionService;
    }

    [Authorize]
    [HttpGet("{id}")]
    public async Task<IActionResult> GetById(string id)
    {
        var subscription = await _subscriptionService.GetByIdAsync(id);
        return subscription is null ? NotFound() : Ok(subscription);
    }

    [Authorize]
    [HttpGet("by-customer/{customerId}")]
    public async Task<IActionResult> GetByCustomer(string customerId)
    {
        var subscriptions = await _subscriptionService.GetByCustomerIdAsync(customerId);
        return Ok(subscriptions);
    }

    [AllowAnonymous]
    [HttpPost]
    public async Task<IActionResult> Create(CreateSubscriptionRequest request)
    {
        if (string.IsNullOrWhiteSpace(request.CustomerId) || string.IsNullOrWhiteSpace(request.PlanId))
        {
            return BadRequest("CustomerId and planId are required.");
        }

        var subscription = await _subscriptionService.CreateAsync(request);
        return CreatedAtAction(nameof(GetById), new { id = subscription.Id }, subscription);
    }

    [Authorize]
    [HttpPatch("{id}")]
    public async Task<IActionResult> Update(string id, UpdateSubscriptionRequest request)
    {
        var subscription = await _subscriptionService.UpdateAsync(id, request);
        return subscription is null ? NotFound() : Ok(subscription);
    }

    [HttpPost("{id}/cancel")]
    public async Task<IActionResult> Cancel(string id)
    {
        var subscription = await _subscriptionService.UpdateStatusAsync(id, SubscriptionStatus.Canceled);
        return subscription is null ? NotFound() : Ok(subscription);
    }
}
