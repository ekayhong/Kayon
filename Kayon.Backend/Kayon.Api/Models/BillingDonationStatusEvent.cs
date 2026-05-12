namespace Kayon.Api.Models;

public class BillingDonationStatusEvent
{
    public string DonationId { get; set; } = string.Empty;
    public string? UserId { get; set; }
    public string? CustomerEmail { get; set; }
    public long AmountMinor { get; set; }
    public string Currency { get; set; } = "eur";
    public string Status { get; set; } = "succeeded";
    public DateTime OccurredAtUtc { get; set; } = DateTime.UtcNow;
}
