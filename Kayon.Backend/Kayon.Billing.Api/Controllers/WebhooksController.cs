using Kayon.Billing.Api.Models;
using Kayon.Billing.Api.Services;
using Microsoft.AspNetCore.Mvc;
using Stripe;
using BillingSubscriptionService = Kayon.Billing.Api.Services.SubscriptionService;

namespace Kayon.Billing.Api.Controllers;

[ApiController]
[Route("donation/webhooks/stripe")]
public class WebhooksController : ControllerBase
{
    private readonly StripeService _stripeService;
    private readonly PaymentService _paymentService;
    private readonly BillingSubscriptionService _subscriptionService;
    private readonly DonationService _donationService;
    private readonly NotificationPublisher _notificationPublisher;

    public WebhooksController(
        StripeService stripeService,
        PaymentService paymentService,
        BillingSubscriptionService subscriptionService,
        DonationService donationService,
        NotificationPublisher notificationPublisher)
    {
        _stripeService = stripeService;
        _paymentService = paymentService;
        _subscriptionService = subscriptionService;
        _donationService = donationService;
        _notificationPublisher = notificationPublisher;
    }

    [HttpPost]
    public async Task<IActionResult> HandleStripeWebhook()
    {
        if (!Request.Headers.TryGetValue("Stripe-Signature", out var signature))
        {
            return BadRequest("Missing Stripe-Signature header.");
        }

        var json = await new StreamReader(HttpContext.Request.Body).ReadToEndAsync();
        Event stripeEvent;

        try
        {
            stripeEvent = _stripeService.ConstructWebhookEvent(json, signature!);
        }
        catch (Exception ex)
        {
            return BadRequest($"Webhook error: {ex.Message}");
        }

        switch (stripeEvent.Type)
        {
            case Events.PaymentIntentSucceeded:
                if (stripeEvent.Data.Object is PaymentIntent successIntent)
                {
                    Console.WriteLine($"[WEBHOOK] PaymentIntentSucceeded: {successIntent.Id}");
                    await _paymentService.UpdateStatusByProviderIdAsync(successIntent.Id, PaymentStatus.Succeeded);
                    
                    // Try to find donation by PaymentIntentId first
                    var donation = await _donationService.UpdateStatusByPaymentIntentIdAsync(
                        successIntent.Id,
                        DonationStatus.Succeeded);
                    
                    // If not found, lookup via Stripe Session (for Checkout flow)
                    if (donation == null)
                    {
                        Console.WriteLine($"[WEBHOOK] Donation not found by PaymentIntent, searching via Stripe Session...");
                        try
                        {
                            var sessionService = new global::Stripe.Checkout.SessionService();
                            var sessions = await sessionService.ListAsync(new global::Stripe.Checkout.SessionListOptions
                            {
                                PaymentIntent = successIntent.Id,
                                Limit = 1
                            });
                            
                            var session = sessions.FirstOrDefault();
                            if (session?.Metadata != null && session.Metadata.TryGetValue("donationId", out var donationId))
                            {
                                Console.WriteLine($"[WEBHOOK] Found donationId {donationId} from Session metadata");
                                donation = await _donationService.UpdateStatusBySessionIdAsync(
                                    session.Id,
                                    DonationStatus.Succeeded,
                                    successIntent.Id,
                                    null);
                            }
                        }
                        catch (Exception ex)
                        {
                            Console.WriteLine($"[WEBHOOK] Error looking up Session: {ex.Message}");
                        }
                    }
                    
                    Console.WriteLine($"[WEBHOOK] Donation status updated for PaymentIntent: {successIntent.Id}");
                    if (donation != null)
                    {
                        await _notificationPublisher.SendDonationNotificationAsync(
                            donation,
                            DonationStatus.Succeeded);
                    }
                }
                break;
            case Events.PaymentIntentPaymentFailed:
                if (stripeEvent.Data.Object is PaymentIntent failedIntent)
                {
                    Console.WriteLine($"[WEBHOOK] PaymentIntentPaymentFailed: {failedIntent.Id}");
                    await _paymentService.UpdateStatusByProviderIdAsync(failedIntent.Id, PaymentStatus.Failed);
                    // Update donation by PaymentIntentId regardless of metadata
                    var donation = await _donationService.UpdateStatusByPaymentIntentIdAsync(
                        failedIntent.Id,
                        DonationStatus.Failed);
                    Console.WriteLine($"[WEBHOOK] Donation status updated for failed PaymentIntent: {failedIntent.Id}");
                    if (donation != null)
                    {
                        await _notificationPublisher.SendDonationNotificationAsync(
                            donation,
                            DonationStatus.Failed);
                    }
                }
                break;
            case Events.InvoicePaymentSucceeded:
                if (stripeEvent.Data.Object is Invoice paidInvoice
                    && !string.IsNullOrWhiteSpace(paidInvoice.SubscriptionId))
                {
                    var donation = await _donationService.UpdateStatusBySubscriptionIdAsync(
                        paidInvoice.SubscriptionId,
                        DonationStatus.Succeeded);
                    if (donation != null)
                    {
                        await _notificationPublisher.SendDonationNotificationAsync(
                            donation,
                            DonationStatus.Succeeded);
                    }
                }
                break;
            case Events.InvoicePaymentFailed:
                if (stripeEvent.Data.Object is Invoice failedInvoice
                    && !string.IsNullOrWhiteSpace(failedInvoice.SubscriptionId))
                {
                    var donation = await _donationService.UpdateStatusBySubscriptionIdAsync(
                        failedInvoice.SubscriptionId,
                        DonationStatus.Failed);
                    if (donation != null)
                    {
                        await _notificationPublisher.SendDonationNotificationAsync(
                            donation,
                            DonationStatus.Failed);
                    }
                }
                break;
            case Events.CustomerSubscriptionDeleted:
                if (stripeEvent.Data.Object is Stripe.Subscription subscriptionDeleted)
                {
                    await _subscriptionService.UpdateStatusByProviderIdAsync(subscriptionDeleted.Id, SubscriptionStatus.Canceled);
                }
                break;
            case Events.CheckoutSessionCompleted:
                if (stripeEvent.Data.Object is Stripe.Checkout.Session checkoutSession)
                {
                    var donation = await _donationService.UpdateStatusBySessionIdAsync(
                        checkoutSession.Id,
                        DonationStatus.Succeeded,
                        checkoutSession.PaymentIntentId,
                        checkoutSession.SubscriptionId);
                    if (donation != null)
                    {
                        await _notificationPublisher.SendDonationNotificationAsync(
                            donation,
                            DonationStatus.Succeeded);
                    }
                }
                break;
        }

        return Ok(new { received = true });
    }
}
