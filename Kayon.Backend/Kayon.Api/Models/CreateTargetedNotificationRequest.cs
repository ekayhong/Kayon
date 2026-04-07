namespace Kayon.Api.Models;

public class CreateTargetedNotificationRequest
{
    public string? Type { get; set; }
    public string Title { get; set; } = string.Empty;
    public string Message { get; set; } = string.Empty;
    public string? ActionUrl { get; set; }

    // If true, the notification is sent to all active users.
    public bool SendToAll { get; set; }

    // Optional list of explicit user IDs to target.
    public List<string>? UserIds { get; set; }
}