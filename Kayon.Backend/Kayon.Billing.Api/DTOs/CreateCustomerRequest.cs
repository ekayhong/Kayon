namespace Kayon.Billing.Api.DTOs;

public class CreateCustomerRequest
{
    public string TenantId { get; set; } = string.Empty;
    public string ExternalUserId { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public bool CreateStripeCustomer { get; set; } = true;
}
