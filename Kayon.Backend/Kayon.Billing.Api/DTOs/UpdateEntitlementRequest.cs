namespace Kayon.Billing.Api.DTOs;

public class UpdateEntitlementRequest
{
    public int? Limit { get; set; }
    public bool? Enabled { get; set; }
}
