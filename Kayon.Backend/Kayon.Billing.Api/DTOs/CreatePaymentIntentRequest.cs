namespace Kayon.Billing.Api.DTOs;

public class CreatePaymentIntentRequest
{
    public string CustomerId { get; set; } = string.Empty;
    public long AmountMinor { get; set; }
    public string Currency { get; set; } = "EUR";
    public string? Description { get; set; }
}
