using Kayon.Api.Models;

namespace Kayon.Api.Services;

public interface INotificationService
{
    Task<PagedResult<UserNotification>> GetByUserAsync(
        string userId,
        int page,
        int pageSize,
        bool unreadOnly);

    Task<int> GetUnreadCountAsync(string userId);
    Task<UserNotification> CreateAsync(UserNotification notification);
    Task<bool> MarkAsReadAsync(string notificationId, string userId);
    Task<int> MarkAllAsReadAsync(string userId);
}
