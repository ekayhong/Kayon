using System.Security.Claims;
using Kayon.Api.Models;
using Kayon.Api.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Kayon.Api.Controllers;

[ApiController]
[Route("api/notifications")]
[Authorize]
public class NotificationsController : ControllerBase
{
    private readonly INotificationService _notificationService;
    private readonly IDeviceTokenService _deviceTokenService;
    private readonly IUserService _userService;
    private readonly NotificationPushServiceV1 _pushService;
    private readonly IConfiguration _configuration;
    private readonly INotificationActionUrlValidator _actionUrlValidator;

    private const string InternalKeyHeader = "X-Internal-Api-Key";

    public NotificationsController(
        INotificationService notificationService,
        IDeviceTokenService deviceTokenService,
        IUserService userService,
        NotificationPushServiceV1 pushService,
        IConfiguration configuration,
        INotificationActionUrlValidator actionUrlValidator)
    {
        _notificationService = notificationService;
        _deviceTokenService = deviceTokenService;
        _userService = userService;
        _pushService = pushService;
        _configuration = configuration;
        _actionUrlValidator = actionUrlValidator;
    }

    [HttpGet]
    public async Task<ActionResult<PagedResult<UserNotification>>> GetAll(
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 20,
        [FromQuery] bool unreadOnly = false)
    {
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrWhiteSpace(userId))
            return Unauthorized("Utilisateur non authentifie");

        var result = await _notificationService.GetByUserAsync(
            userId,
            page,
            pageSize,
            unreadOnly);

        return Ok(result);
    }

    [HttpGet("unread-count")]
    public async Task<ActionResult> GetUnreadCount()
    {
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrWhiteSpace(userId))
            return Unauthorized("Utilisateur non authentifie");

        var count = await _notificationService.GetUnreadCountAsync(userId);
        return Ok(new { count });
    }

    [HttpPost]
    public async Task<ActionResult<UserNotification>> Create(
        [FromBody] CreateNotificationRequest request)
    {
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrWhiteSpace(userId))
            return Unauthorized("Utilisateur non authentifie");

        if (string.IsNullOrWhiteSpace(request.Title) || string.IsNullOrWhiteSpace(request.Message))
            return BadRequest("Title and message are required.");

        if (!_actionUrlValidator.TryNormalize(request.ActionUrl, out var normalizedActionUrl, out var actionUrlError))
            return BadRequest(actionUrlError ?? "Invalid actionUrl.");

        var notification = new UserNotification
        {
            UserId = userId,
            Type = string.IsNullOrWhiteSpace(request.Type) ? "info" : request.Type,
            Title = request.Title,
            Message = request.Message,
            ActionUrl = normalizedActionUrl
        };

        var created = await _notificationService.CreateAsync(notification);
        return Ok(created);
    }

    [HttpPost("dispatch")]
    [Authorize(Roles = nameof(UserRole.SuperAdmin))]
    public async Task<ActionResult> Dispatch(
        [FromBody] CreateTargetedNotificationRequest request)
    {
        var senderUserId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrWhiteSpace(senderUserId))
            return Unauthorized("Utilisateur non authentifie");

        if (string.IsNullOrWhiteSpace(request.Title) || string.IsNullOrWhiteSpace(request.Message))
            return BadRequest("Title and message are required.");

        if (!_actionUrlValidator.TryNormalize(request.ActionUrl, out var normalizedActionUrl, out var actionUrlError))
            return BadRequest(actionUrlError ?? "Invalid actionUrl.");

        var hasExplicitUserIds = false;
        if (request.UserIds != null)
        {
            foreach (var userId in request.UserIds)
            {
                if (!string.IsNullOrWhiteSpace(userId))
                {
                    hasExplicitUserIds = true;
                    break;
                }
            }
        }

        if (request.SendToAll && hasExplicitUserIds)
            return BadRequest("Invalid target mode: sendToAll cannot be combined with userIds.");

        if (!request.SendToAll && !hasExplicitUserIds)
            return BadRequest("Invalid target mode: provide userIds or set sendToAll to true.");

        var targetUserIds = new HashSet<string>(StringComparer.Ordinal);

        if (request.SendToAll)
        {
            var allUsers = await _userService.GetAllAsync();
            foreach (var user in allUsers)
            {
                if (!string.IsNullOrWhiteSpace(user.Id) && user.IsActive && !user.IsDeleted)
                {
                    targetUserIds.Add(user.Id);
                }
            }
        }

        if (request.UserIds != null)
        {
            foreach (var userId in request.UserIds)
            {
                var normalized = userId?.Trim();
                if (!string.IsNullOrWhiteSpace(normalized))
                {
                    targetUserIds.Add(normalized);
                }
            }
        }

        if (targetUserIds.Count == 0)
            return BadRequest("No target users were provided.");

        var skippedUserIds = new List<string>();
        var createdCount = 0;
        var notificationType = string.IsNullOrWhiteSpace(request.Type) ? "info" : request.Type;

        foreach (var targetUserId in targetUserIds)
        {
            try
            {
                _ = await _userService.GetByIdAsync(targetUserId);
            }
            catch (KeyNotFoundException)
            {
                skippedUserIds.Add(targetUserId);
                continue;
            }

            var notification = new UserNotification
            {
                UserId = targetUserId,
                Type = notificationType,
                Title = request.Title,
                Message = request.Message,
                ActionUrl = normalizedActionUrl
            };

            await _notificationService.CreateAsync(notification);
            createdCount++;
        }

        return Ok(new
        {
            createdCount,
            skippedCount = skippedUserIds.Count,
            skippedUserIds
        });
    }

    [HttpPost("{id}/read")]
    public async Task<ActionResult> MarkAsRead(string id)
    {
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrWhiteSpace(userId))
            return Unauthorized("Utilisateur non authentifie");

        var updated = await _notificationService.MarkAsReadAsync(id, userId);
        if (!updated) return NotFound();
        return NoContent();
    }

    [HttpPost("read-all")]
    public async Task<ActionResult> MarkAllAsRead()
    {
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrWhiteSpace(userId))
            return Unauthorized("Utilisateur non authentifie");

        var updatedCount = await _notificationService.MarkAllAsReadAsync(userId);
        return Ok(new { updatedCount });
    }

    [HttpPost("devices")]
    public async Task<ActionResult> RegisterDevice(
        [FromBody] RegisterDeviceTokenRequest request)
    {
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrWhiteSpace(userId))
            return Unauthorized("Utilisateur non authentifie");

        if (string.IsNullOrWhiteSpace(request.Token))
            return BadRequest("Token is required");

        var registered = await _deviceTokenService.RegisterAsync(
            userId,
            request.Token,
            request.Platform);

        return Ok(registered);
    }

    [HttpDelete("devices")]
    public async Task<ActionResult> UnregisterDevice(
        [FromQuery] string token)
    {
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrWhiteSpace(userId))
            return Unauthorized("Utilisateur non authentifie");

        if (string.IsNullOrWhiteSpace(token))
            return BadRequest("Token is required");

        var updated = await _deviceTokenService.UnregisterAsync(userId, token);
        if (!updated) return NotFound();
        return NoContent();
    }

    [HttpPost("internal/by-email")]
    [AllowAnonymous]
    public async Task<ActionResult<UserNotification>> CreateForEmail(
        [FromBody] CreateNotificationByEmailRequest request)
    {
        if (!Request.Headers.TryGetValue(InternalKeyHeader, out var apiKeyHeader))
            return Unauthorized("Missing internal API key");

        var expectedKey = _configuration["InternalApiKey"] ?? string.Empty;
        if (string.IsNullOrWhiteSpace(expectedKey) || apiKeyHeader != expectedKey)
            return Unauthorized("Invalid internal API key");

        if (string.IsNullOrWhiteSpace(request.Email) ||
            string.IsNullOrWhiteSpace(request.Title) ||
            string.IsNullOrWhiteSpace(request.Message))
        {
            return BadRequest("Email, title and message are required.");
        }

        if (!_actionUrlValidator.TryNormalize(request.ActionUrl, out var normalizedActionUrl, out var actionUrlError))
            return BadRequest(actionUrlError ?? "Invalid actionUrl.");

        var user = await _userService.GetByEmailAsync(request.Email);
        if (user == null)
            return NotFound("User not found for email");

        var notification = new UserNotification
        {
            UserId = user.Id,
            Type = string.IsNullOrWhiteSpace(request.Type) ? "info" : request.Type,
            Title = request.Title,
            Message = request.Message,
            ActionUrl = normalizedActionUrl
        };

        var created = await _notificationService.CreateAsync(notification);
        return Ok(created);
    }

    [HttpPost("internal/by-user-id")]
    [AllowAnonymous]
    public async Task<ActionResult<UserNotification>> CreateForUserId(
        [FromBody] CreateNotificationByUserIdRequest request)
    {
        if (!Request.Headers.TryGetValue(InternalKeyHeader, out var apiKeyHeader))
            return Unauthorized("Missing internal API key");

        var expectedKey = _configuration["InternalApiKey"] ?? string.Empty;
        if (string.IsNullOrWhiteSpace(expectedKey) || apiKeyHeader != expectedKey)
            return Unauthorized("Invalid internal API key");

        if (string.IsNullOrWhiteSpace(request.UserId) ||
            string.IsNullOrWhiteSpace(request.Title) ||
            string.IsNullOrWhiteSpace(request.Message))
        {
            return BadRequest("UserId, title and message are required.");
        }

        if (!_actionUrlValidator.TryNormalize(request.ActionUrl, out var normalizedActionUrl, out var actionUrlError))
            return BadRequest(actionUrlError ?? "Invalid actionUrl.");

        try
        {
            _ = await _userService.GetByIdAsync(request.UserId);
        }
        catch (KeyNotFoundException)
        {
            return NotFound("User not found for userId");
        }

        var notification = new UserNotification
        {
            UserId = request.UserId,
            Type = string.IsNullOrWhiteSpace(request.Type) ? "info" : request.Type,
            Title = request.Title,
            Message = request.Message,
            ActionUrl = normalizedActionUrl
        };

        var created = await _notificationService.CreateAsync(notification);
        return Ok(created);
    }

    [HttpPost("push/test")]
    public async Task<ActionResult> SendTestPush(
        [FromBody] TestPushRequest request)
    {
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrWhiteSpace(userId))
            return Unauthorized("Utilisateur non authentifie");

        if (string.IsNullOrWhiteSpace(request.Title) || string.IsNullOrWhiteSpace(request.Message))
            return BadRequest("Title and message are required.");

        await _pushService.SendTestAsync(userId, request.Title, request.Message);
        return Ok(new { status = "sent" });
    }
}
