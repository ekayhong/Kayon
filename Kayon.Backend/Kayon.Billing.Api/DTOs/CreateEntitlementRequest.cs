namespace Kayon.Billing.Api.DTOs;

public class CreateEntitlementRequest
{
    public string CustomerId { get; set; } = string.Empty;
    public string Feature { get; set; } = string.Empty;
    public int? Limit { get; set; }
    public bool Enabled { get; set; } = true;
}
