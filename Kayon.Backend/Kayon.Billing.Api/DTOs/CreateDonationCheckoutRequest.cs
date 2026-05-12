namespace Kayon.Billing.Api.DTOs;

public class CreateDonationCheckoutRequest
{
    public long AmountMinor { get; set; }
    public string Currency { get; set; } = "EUR";
    public string Interval { get; set; } = "one_time";
    public string? UserId { get; set; }
    public string? CustomerEmail { get; set; }
}
