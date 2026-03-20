namespace Kayon.Billing.Api.DTOs;

public class UpdateSubscriptionRequest
{
    public string? PlanId { get; set; }
    public int? Quantity { get; set; }
}
