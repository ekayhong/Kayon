using Kayon.Billing.Api.Configurations;
using Kayon.Billing.Api.DTOs;
using Microsoft.Extensions.Options;
using Kayon.Billing.Api.Models;
using Stripe;
using Stripe.Checkout;

namespace Kayon.Billing.Api.Services;

public class StripeService
{
    private readonly StripeSettings _settings;
    private readonly ILogger<StripeService> _logger;
    private const string StripeApiVersion = "2023-10-16";

    public StripeService(IOptions<StripeSettings> options, ILogger<StripeService> logger)
    {
        _settings = options.Value;
        _logger = logger;
        StripeConfiguration.ApiKey = _settings.ApiKey;
        LogStripeSettings("init");
    }

    public async Task<string?> CreateCustomerAsync(string email, string externalUserId)
    {
        LogStripeSettings("create-customer");
        if (string.IsNullOrWhiteSpace(_settings.ApiKey))
        {
            return null;
        }

        var service = new Stripe.CustomerService();
        var customer = await service.CreateAsync(new CustomerCreateOptions
        {
            Email = email,
            Metadata = new Dictionary<string, string>
            {
                ["externalUserId"] = externalUserId
            }
        });

        return customer.Id;
    }

    public async Task<PaymentIntent> CreatePaymentIntentAsync(CreatePaymentIntentRequest request)
    {
        LogStripeSettings("create-payment-intent");
        if (string.IsNullOrWhiteSpace(_settings.ApiKey))
        {
            throw new InvalidOperationException("Stripe API key is missing.");
        }

        var service = new PaymentIntentService();
        var options = new PaymentIntentCreateOptions
        {
            Amount = request.AmountMinor,
            Currency = request.Currency.ToLowerInvariant(),
            Description = request.Description,
            Metadata = new Dictionary<string, string>
            {
                ["customerId"] = request.CustomerId
            },
            AutomaticPaymentMethods = new PaymentIntentAutomaticPaymentMethodsOptions
            {
                Enabled = true
            }
        };

        return await service.CreateAsync(options);
    }

    public async Task<DonationSubscriptionIntentResult> CreateDonationSubscriptionIntentAsync(
        string donationId,
        long amountMinor,
        string currency,
        string? customerEmail)
    {
        LogStripeSettings("donation-subscription-intent");
        if (string.IsNullOrWhiteSpace(_settings.ApiKey))
        {
            throw new InvalidOperationException("Stripe API key is missing.");
        }

        var customerService = new Stripe.CustomerService();
        var customer = await customerService.CreateAsync(new CustomerCreateOptions
        {
            Email = string.IsNullOrWhiteSpace(customerEmail) ? null : customerEmail
        });

        var ephemeralKeyService = new Stripe.EphemeralKeyService();
        var ephemeralKey = await ephemeralKeyService.CreateAsync(
            new EphemeralKeyCreateOptions { Customer = customer.Id });

        // Create Product
        var productService = new Stripe.ProductService();
        var product = await productService.CreateAsync(new ProductCreateOptions
        {
            Name = "Donation"
        });

        var subscriptionService = new Stripe.SubscriptionService();
        var subscription = await subscriptionService.CreateAsync(new SubscriptionCreateOptions
        {
            Customer = customer.Id,
            PaymentBehavior = "default_incomplete",
            Items = new List<SubscriptionItemOptions>
            {
                new()
                {
                    PriceData = new SubscriptionItemPriceDataOptions
                    {
                        Currency = currency.ToLowerInvariant(),
                        UnitAmount = amountMinor,
                        Recurring = new SubscriptionItemPriceDataRecurringOptions
                        {
                            Interval = "month"
                        },
                        Product = product.Id
                    }
                }
            },
            Metadata = new Dictionary<string, string>
            {
                ["donationId"] = donationId
            },
            Expand = new List<string> { "latest_invoice.payment_intent" }
        });

        var paymentIntent = subscription.LatestInvoice?.PaymentIntent;
        if (paymentIntent?.ClientSecret is null)
        {
            throw new InvalidOperationException("Stripe subscription payment intent was not created.");
        }

        return new DonationSubscriptionIntentResult
        {
            ClientSecret = paymentIntent.ClientSecret,
            CustomerId = customer.Id,
            EphemeralKey = ephemeralKey.Secret,
            SubscriptionId = subscription.Id,
            PaymentIntentId = paymentIntent.Id
        };
    }

    public async Task<PaymentIntent> CreateDonationPaymentIntentAsync(
        string donationId,
        long amountMinor,
        string currency,
        string? customerEmail)
    {
        LogStripeSettings("donation-payment-intent");
        if (string.IsNullOrWhiteSpace(_settings.ApiKey))
        {
            throw new InvalidOperationException("Stripe API key is missing.");
        }

        var service = new PaymentIntentService();
        var options = new PaymentIntentCreateOptions
        {
            Amount = amountMinor,
            Currency = currency.ToLowerInvariant(),
            Description = "Donation",
            ReceiptEmail = string.IsNullOrWhiteSpace(customerEmail) ? null : customerEmail,
            Metadata = new Dictionary<string, string>
            {
                ["donationId"] = donationId
            },
            AutomaticPaymentMethods = new PaymentIntentAutomaticPaymentMethodsOptions
            {
                Enabled = true
            }
        };

        return await service.CreateAsync(options);
    }

    public Event ConstructWebhookEvent(string payload, string signatureHeader)
    {
        LogStripeSettings("webhook-construct");
        if (string.IsNullOrWhiteSpace(_settings.WebhookSecret))
        {
            throw new InvalidOperationException("Stripe webhook secret is missing.");
        }

        return EventUtility.ConstructEvent(payload, signatureHeader, _settings.WebhookSecret, throwOnApiVersionMismatch: false);
    }

    public async Task<Session> CreateDonationCheckoutSessionAsync(
        string donationId,
        long amountMinor,
        string currency,
        DonationInterval interval,
        string? customerEmail)
    {
        LogStripeSettings("donation-checkout");
        if (string.IsNullOrWhiteSpace(_settings.ApiKey))
        {
            throw new InvalidOperationException("Stripe API key is missing.");
        }

        var isRecurring = interval == DonationInterval.Monthly;
        var mode = isRecurring ? "subscription" : "payment";

        var lineItem = new SessionLineItemOptions
        {
            Quantity = 1,
            PriceData = new SessionLineItemPriceDataOptions
            {
                Currency = currency.ToLowerInvariant(),
                UnitAmount = amountMinor,
                ProductData = new SessionLineItemPriceDataProductDataOptions
                {
                    Name = "Donation"
                },
                Recurring = isRecurring
                    ? new SessionLineItemPriceDataRecurringOptions
                    {
                        Interval = "month"
                    }
                    : null
            }
        };

        var options = new SessionCreateOptions
        {
            Mode = mode,
            SuccessUrl = _settings.SuccessUrl,
            CancelUrl = _settings.CancelUrl,
            CustomerEmail = string.IsNullOrWhiteSpace(customerEmail) ? null : customerEmail,
            PaymentMethodTypes = new List<string> { "card" },
            LineItems = new List<SessionLineItemOptions> { lineItem },
            Metadata = new Dictionary<string, string>
            {
                ["donationId"] = donationId
            }
        };

        var service = new SessionService();
        return await service.CreateAsync(options);
    }

    private void LogStripeSettings(string context)
    {
        var apiKey = Redact(_settings.ApiKey);
        var webhookSecret = Redact(_settings.WebhookSecret);

        _logger.LogWarning($"Stripe settings ({context}) apiKey={apiKey} webhookSecret={webhookSecret}");
    }

    private static string Redact(string? value)
    {
        if (string.IsNullOrWhiteSpace(value))
        {
            return "<empty>";
        }

        return value.Length <= 8
            ? "***"
            : $"{value[..4]}***{value[^4..]}";
    }
}
