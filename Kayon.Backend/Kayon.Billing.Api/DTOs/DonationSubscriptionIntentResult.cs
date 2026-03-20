namespace Kayon.Billing.Api.DTOs;

public class DonationSubscriptionIntentResult
{
    public string ClientSecret { get; set; } = string.Empty;
    public string CustomerId { get; set; } = string.Empty;
    public string EphemeralKey { get; set; } = string.Empty;
    public string SubscriptionId { get; set; } = string.Empty;
    public string? PaymentIntentId { get; set; }
}
