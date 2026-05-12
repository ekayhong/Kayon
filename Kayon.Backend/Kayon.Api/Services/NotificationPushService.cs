using System.Net.Http.Json;
using Kayon.Api.Configurations;
using Kayon.Api.Models;
using Microsoft.Extensions.Options;

namespace Kayon.Api.Services;

public class NotificationPushService
{
    private readonly HttpClient _httpClient;
    private readonly FcmSettings _settings;
    private readonly IDeviceTokenService _deviceTokenService;
    private readonly ILogger<NotificationPushService> _logger;

    public NotificationPushService(
        HttpClient httpClient,
        IOptions<FcmSettings> settings,
        IDeviceTokenService deviceTokenService,
        ILogger<NotificationPushService> logger)
    {
        _httpClient = httpClient;
        _settings = settings.Value;
        _deviceTokenService = deviceTokenService;
        _logger = logger;
    }

    public async Task SendAsync(UserNotification notification)
    {
        if (string.IsNullOrWhiteSpace(_settings.ServerKey))
        {
            _logger.LogWarning("FCM server key is missing. Push skipped.");
            return;
        }

        var tokens = await _deviceTokenService.GetActiveTokensAsync(notification.UserId);
        if (tokens.Count == 0)
            return;

        foreach (var token in tokens)
        {
            var payload = new
            {
                to = token.Token,
                notification = new
                {
                    title = notification.Title,
                    body = notification.Message
                },
                data = new
                {
                    type = notification.Type,
                    actionUrl = notification.ActionUrl ?? string.Empty,
                    notificationId = notification.Id
                }
            };

            using var request = new HttpRequestMessage(
                HttpMethod.Post,
                "https://fcm.googleapis.com/fcm/send");

            request.Headers.TryAddWithoutValidation(
                "Authorization",
                $"key={_settings.ServerKey}");
            request.Headers.TryAddWithoutValidation("Sender", $"id={_settings.SenderId}");
            request.Content = JsonContent.Create(payload);

            try
            {
                var response = await _httpClient.SendAsync(request);
                if (!response.IsSuccessStatusCode)
                {
                    var body = await response.Content.ReadAsStringAsync();
                    _logger.LogWarning(
                        "FCM send failed. Status={Status} Body={Body}",
                        response.StatusCode,
                        body);
                }
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "FCM send failed with exception.");
            }
        }
    }

    public async Task SendTestAsync(string userId, string title, string message)
    {
        if (string.IsNullOrWhiteSpace(_settings.ServerKey))
        {
            _logger.LogWarning("FCM server key is missing. Push skipped.");
            return;
        }

        var tokens = await _deviceTokenService.GetActiveTokensAsync(userId);
        if (tokens.Count == 0)
            return;

        foreach (var token in tokens)
        {
            var payload = new
            {
                to = token.Token,
                notification = new
                {
                    title,
                    body = message
                },
                data = new
                {
                    type = "test",
                    actionUrl = string.Empty
                }
            };

            using var request = new HttpRequestMessage(
                HttpMethod.Post,
                "https://fcm.googleapis.com/fcm/send");

            request.Headers.TryAddWithoutValidation(
                "Authorization",
                $"key={_settings.ServerKey}");
            request.Headers.TryAddWithoutValidation("Sender", $"id={_settings.SenderId}");
            request.Content = JsonContent.Create(payload);

            try
            {
                var response = await _httpClient.SendAsync(request);
                if (!response.IsSuccessStatusCode)
                {
                    var body = await response.Content.ReadAsStringAsync();
                    _logger.LogWarning(
                        "FCM test send failed. Status={Status} Body={Body}",
                        response.StatusCode,
                        body);
                }
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "FCM test send failed with exception.");
            }
        }
    }
}
