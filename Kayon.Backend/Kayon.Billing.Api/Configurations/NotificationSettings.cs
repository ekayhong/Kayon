namespace Kayon.Billing.Api.Configurations;

public class NotificationSettings
{
    public string ApiBaseUrl { get; set; } = string.Empty;
    public string ApiKey { get; set; } = string.Empty;
    public string EndpointPath { get; set; } = "/api/notifications/internal/by-email";
    public string EndpointPathByUserId { get; set; } = "/api/notifications/internal/by-user-id";
}
