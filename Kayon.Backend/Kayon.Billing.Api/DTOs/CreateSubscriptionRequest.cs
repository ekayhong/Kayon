namespace Kayon.Billing.Api.DTOs;

public class CreateSubscriptionRequest
{
    public string CustomerId { get; set; } = string.Empty;
    public string PlanId { get; set; } = string.Empty;
    public int Quantity { get; set; } = 1;
}
