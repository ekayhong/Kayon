namespace Kayon.Api.Models;

public class CreateNotificationByUserIdRequest
{
    public string UserId { get; set; } = string.Empty;
    public string? Type { get; set; }
    public string Title { get; set; } = string.Empty;
    public string Message { get; set; } = string.Empty;
    public string? ActionUrl { get; set; }
}