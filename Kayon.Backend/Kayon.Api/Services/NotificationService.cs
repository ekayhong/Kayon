using Kayon.Api.Configurations;
using Kayon.Api.Models;
using Microsoft.AspNetCore.SignalR;
using MongoDB.Driver;

namespace Kayon.Api.Services;

public class NotificationService : INotificationService
{
    private readonly IMongoCollection<UserNotification> _notifications;
    private readonly NotificationPushServiceV1 _pushService;
    private readonly IHubContext<Kayon.Api.Hubs.NotificationHub> _hubContext;

    public NotificationService(
        IMongoDatabase database,
        NotificationPushServiceV1 pushService,
        IHubContext<Kayon.Api.Hubs.NotificationHub> hubContext)
    {
        _notifications = database.GetCollection<UserNotification>(
            MongoDbSettings.Collections.Notifications);
        _pushService = pushService;
        _hubContext = hubContext;
    }

    public async Task<PagedResult<UserNotification>> GetByUserAsync(
        string userId,
        int page,
        int pageSize,
        bool unreadOnly)
    {
        var filter = Builders<UserNotification>.Filter.Eq(n => n.UserId, userId);

        if (unreadOnly)
        {
            filter = Builders<UserNotification>.Filter.And(
                filter,
                Builders<UserNotification>.Filter.Eq(n => n.IsRead, false));
        }

        var totalCount = await _notifications.CountDocumentsAsync(filter);
        var items = await _notifications
            .Find(filter)
            .SortByDescending(n => n.CreatedAtUtc)
            .Skip((page - 1) * pageSize)
            .Limit(pageSize)
            .ToListAsync();

        return new PagedResult<UserNotification>
        {
            Items = items,
            TotalCount = (int)totalCount,
            Page = page,
            PageSize = pageSize
        };
    }

    public async Task<int> GetUnreadCountAsync(string userId)
    {
        var filter = Builders<UserNotification>.Filter.And(
            Builders<UserNotification>.Filter.Eq(n => n.UserId, userId),
            Builders<UserNotification>.Filter.Eq(n => n.IsRead, false));

        var count = await _notifications.CountDocumentsAsync(filter);
        return (int)count;
    }

    public async Task<UserNotification> CreateAsync(UserNotification notification)
    {
        notification.CreatedAtUtc = DateTime.UtcNow;
        notification.IsRead = false;
        await _notifications.InsertOneAsync(notification);
        await _hubContext.Clients.Group(notification.UserId)
            .SendAsync("notification", notification);
        await _pushService.SendAsync(notification);
        return notification;
    }

    public async Task<bool> MarkAsReadAsync(string notificationId, string userId)
    {
        var filter = Builders<UserNotification>.Filter.And(
            Builders<UserNotification>.Filter.Eq(n => n.Id, notificationId),
            Builders<UserNotification>.Filter.Eq(n => n.UserId, userId));

        var update = Builders<UserNotification>.Update
            .Set(n => n.IsRead, true)
            .Set(n => n.ReadAtUtc, DateTime.UtcNow);

        var result = await _notifications.UpdateOneAsync(filter, update);
        return result.MatchedCount > 0;
    }

    public async Task<int> MarkAllAsReadAsync(string userId)
    {
        var filter = Builders<UserNotification>.Filter.And(
            Builders<UserNotification>.Filter.Eq(n => n.UserId, userId),
            Builders<UserNotification>.Filter.Eq(n => n.IsRead, false));

        var update = Builders<UserNotification>.Update
            .Set(n => n.IsRead, true)
            .Set(n => n.ReadAtUtc, DateTime.UtcNow);

        var result = await _notifications.UpdateManyAsync(filter, update);
        return (int)result.ModifiedCount;
    }
}
