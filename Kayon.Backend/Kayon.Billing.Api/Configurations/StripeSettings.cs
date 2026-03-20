namespace Kayon.Billing.Api.Configurations;

public class StripeSettings
{
    public string ApiKey { get; set; } = string.Empty;
    public string WebhookSecret { get; set; } = string.Empty;
    public string SuccessUrl { get; set; } = "http://localhost:8081";
    public string CancelUrl { get; set; } = "http://localhost:8081";
}
