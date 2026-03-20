namespace Kayon.Billing.Api.DTOs;

public class CreateDonationSubscriptionIntentRequest
{
    public long AmountMinor { get; set; }
    public string Currency { get; set; } = "EUR";
    public string? UserId { get; set; }
    public string? CustomerEmail { get; set; }
}
