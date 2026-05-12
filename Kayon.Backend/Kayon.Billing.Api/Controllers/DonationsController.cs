using Kayon.Billing.Api.DTOs;
using Kayon.Billing.Api.Models;
using Kayon.Billing.Api.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Kayon.Billing.Api.Controllers;

[ApiController]
[Route("donation/donations")]
public class DonationsController : ControllerBase
{
    private readonly DonationService _donationService;
    private readonly StripeService _stripeService;

    public DonationsController(DonationService donationService, StripeService stripeService)
    {
        _donationService = donationService;
        _stripeService = stripeService;
    }

    [AllowAnonymous]
    [HttpGet]
    public async Task<IActionResult> GetAll()
    {
        var donations = await _donationService.GetAllAsync();
        return Ok(donations);
    }

    [AllowAnonymous]
    [HttpGet("{id}")]
    public async Task<IActionResult> GetById(string id)
    {
        var donation = await _donationService.GetByIdAsync(id);
        if (donation == null)
        {
            return NotFound($"Donation with id {id} not found.");
        }
        return Ok(donation);
    }

    [AllowAnonymous]
    [HttpPost("checkout")]
    public async Task<IActionResult> CreateCheckout(CreateDonationCheckoutRequest request)
    {
        if (request.AmountMinor <= 0)
        {
            return BadRequest("Amount must be greater than zero.");
        }

        if (string.IsNullOrWhiteSpace(request.UserId) &&
            string.IsNullOrWhiteSpace(request.CustomerEmail))
        {
            return BadRequest("UserId or customerEmail is required.");
        }

        var interval = request.Interval.Trim().ToLowerInvariant() switch
        {
            "monthly" => DonationInterval.Monthly,
            _ => DonationInterval.OneTime
        };

        var donation = new Donation
        {
            AmountMinor = request.AmountMinor,
            Currency = request.Currency.Trim().ToUpperInvariant(),
            Interval = interval,
            Status = DonationStatus.Pending,
            UserId = string.IsNullOrWhiteSpace(request.UserId) ? null : request.UserId.Trim(),
            CustomerEmail = string.IsNullOrWhiteSpace(request.CustomerEmail)
                ? null
                : request.CustomerEmail.Trim()
        };

        donation = await _donationService.CreateAsync(donation);

        var session = await _stripeService.CreateDonationCheckoutSessionAsync(
            donationId: donation.Id,
            amountMinor: donation.AmountMinor,
            currency: donation.Currency,
            interval: donation.Interval,
            customerEmail: donation.CustomerEmail);

        await _donationService.UpdateSessionIdAsync(donation.Id, session.Id);

        return Ok(new
        {
            url = session.Url,
            sessionId = session.Id,
            donationId = donation.Id
        });
    }

    [AllowAnonymous]
    [HttpPost("intent")]
    public async Task<IActionResult> CreateDonationPaymentIntent(CreateDonationPaymentIntentRequest request)
    {
        if (request.AmountMinor <= 0)
        {
            return BadRequest("Amount must be greater than zero.");
        }

        if (string.IsNullOrWhiteSpace(request.UserId) &&
            string.IsNullOrWhiteSpace(request.CustomerEmail))
        {
            return BadRequest("UserId or customerEmail is required.");
        }

        var donation = new Donation
        {
            AmountMinor = request.AmountMinor,
            Currency = request.Currency.Trim().ToUpperInvariant(),
            Interval = DonationInterval.OneTime,
            Status = DonationStatus.Pending,
            UserId = string.IsNullOrWhiteSpace(request.UserId) ? null : request.UserId.Trim(),
            CustomerEmail = string.IsNullOrWhiteSpace(request.CustomerEmail)
                ? null
                : request.CustomerEmail.Trim()
        };

        donation = await _donationService.CreateAsync(donation);

        var intent = await _stripeService.CreateDonationPaymentIntentAsync(
            donationId: donation.Id,
            amountMinor: donation.AmountMinor,
            currency: donation.Currency,
            customerEmail: donation.CustomerEmail);

        await _donationService.UpdatePaymentIntentIdAsync(donation.Id, intent.Id);

        return Ok(new
        {
            clientSecret = intent.ClientSecret,
            donationId = donation.Id
        });
    }

    [AllowAnonymous]
    [HttpPost("subscription-intent")]
    public async Task<IActionResult> CreateDonationSubscriptionIntent(
        CreateDonationSubscriptionIntentRequest request)
    {
        if (request.AmountMinor <= 0)
        {
            return BadRequest("Amount must be greater than zero.");
        }

        if (string.IsNullOrWhiteSpace(request.UserId) &&
            string.IsNullOrWhiteSpace(request.CustomerEmail))
        {
            return BadRequest("UserId or customerEmail is required.");
        }

        var donation = new Donation
        {
            AmountMinor = request.AmountMinor,
            Currency = request.Currency.Trim().ToUpperInvariant(),
            Interval = DonationInterval.Monthly,
            Status = DonationStatus.Pending,
            UserId = string.IsNullOrWhiteSpace(request.UserId) ? null : request.UserId.Trim(),
            CustomerEmail = string.IsNullOrWhiteSpace(request.CustomerEmail)
                ? null
                : request.CustomerEmail.Trim()
        };

        donation = await _donationService.CreateAsync(donation);

        var result = await _stripeService.CreateDonationSubscriptionIntentAsync(
            donationId: donation.Id,
            amountMinor: donation.AmountMinor,
            currency: donation.Currency,
            customerEmail: donation.CustomerEmail);

        await _donationService.UpdateSubscriptionAsync(
            donation.Id,
            result.SubscriptionId,
            result.PaymentIntentId);

        return Ok(new
        {
            clientSecret = result.ClientSecret,
            customerId = result.CustomerId,
            ephemeralKeySecret = result.EphemeralKey,
            subscriptionId = result.SubscriptionId,
            donationId = donation.Id
        });
    }
}
