using Kayon.Billing.Api.Models;

namespace Kayon.Billing.Api.DTOs;

public class CreatePlanRequest
{
    public string Code { get; set; } = string.Empty;
    public string Name { get; set; } = string.Empty;
    public long AmountMinor { get; set; }
    public string Currency { get; set; } = "EUR";
    public BillingInterval Interval { get; set; } = BillingInterval.Month;
}
