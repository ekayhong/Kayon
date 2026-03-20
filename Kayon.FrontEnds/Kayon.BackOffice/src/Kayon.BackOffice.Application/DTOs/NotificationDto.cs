namespace Kayon.BackOffice.Application.DTOs;

public record NotificationDto(
    string Id,
    string Title,
    string Body,
    string? TargetAgencyId,
    DateTime SentAt
);

public record SendGlobalNotificationDto(string Title, string Body, string? TargetAgencyId = null);
