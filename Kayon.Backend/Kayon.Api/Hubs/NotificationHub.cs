using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.SignalR;

namespace Kayon.Api.Hubs;

[Authorize]
public class NotificationHub : Hub
{
    private readonly ILogger<NotificationHub> _logger;

    public NotificationHub(ILogger<NotificationHub> logger)
    {
        _logger = logger;
    }

    public override async Task OnConnectedAsync()
    {
        var userId = Context.User?.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (!string.IsNullOrWhiteSpace(userId))
        {
            await Groups.AddToGroupAsync(Context.ConnectionId, userId);
            _logger.LogInformation(
                "✅ SignalR: User {UserId} connected (ConnectionId: {ConnectionId})",
                userId,
                Context.ConnectionId);
        }
        else
        {
            _logger.LogWarning(
                "⚠️  SignalR: Connection without userId (ConnectionId: {ConnectionId})",
                Context.ConnectionId);
        }
        await base.OnConnectedAsync();
    }

    public override async Task OnDisconnectedAsync(Exception? exception)
    {
        var userId = Context.User?.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (!string.IsNullOrWhiteSpace(userId))
        {
            await Groups.RemoveFromGroupAsync(Context.ConnectionId, userId);
            _logger.LogInformation(
                "🔌 SignalR: User {UserId} disconnected (ConnectionId: {ConnectionId})",
                userId,
                Context.ConnectionId);
        }
        
        if (exception != null)
        {
            _logger.LogError(
                exception,
                "❌ SignalR: Disconnection error (ConnectionId: {ConnectionId})",
                Context.ConnectionId);
        }
        
        await base.OnDisconnectedAsync(exception);
    }
}
