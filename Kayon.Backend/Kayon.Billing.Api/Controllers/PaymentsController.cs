using Kayon.Billing.Api.DTOs;
using Kayon.Billing.Api.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Kayon.Billing.Api.Controllers;

[Authorize]
[ApiController]
[Route("donation/payments")]
public class PaymentsController : ControllerBase
{
    private readonly StripeService _stripeService;
    private readonly PaymentService _paymentService;

    public PaymentsController(StripeService stripeService, PaymentService paymentService)
    {
        _stripeService = stripeService;
        _paymentService = paymentService;
    }

    [HttpGet("{id}")]
    public async Task<IActionResult> GetById(string id)
    {
        var payment = await _paymentService.GetByIdAsync(id);
        return payment is null ? NotFound() : Ok(payment);
    }

    [HttpPost("intent")]
    public async Task<IActionResult> CreatePaymentIntent(CreatePaymentIntentRequest request)
    {
        if (request.AmountMinor <= 0 || string.IsNullOrWhiteSpace(request.CustomerId))
        {
            return BadRequest("CustomerId and amount are required.");
        }

        var intent = await _stripeService.CreatePaymentIntentAsync(request);
        var payment = await _paymentService.CreateAsync(request, intent.Id);

        return Ok(new
        {
            clientSecret = intent.ClientSecret,
            payment
        });
    }
}
