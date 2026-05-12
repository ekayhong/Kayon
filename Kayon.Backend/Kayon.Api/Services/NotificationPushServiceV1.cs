using System.Net.Http.Json;
using Google.Apis.Auth.OAuth2;
using Kayon.Api.Configurations;
using Kayon.Api.Models;
using Microsoft.Extensions.Options;

namespace Kayon.Api.Services;

/// <summary>
/// FCM Cloud Messaging v1 API service using OAuth2 authentication.
/// This is the modern replacement for the deprecated fcm/send endpoint.
/// </summary>
public class NotificationPushServiceV1
{
    private readonly FirebaseSettings _settings;
    private readonly IDeviceTokenService _deviceTokenService;
    private readonly ILogger<NotificationPushServiceV1> _logger;
    private GoogleCredential? _credential;
    private string? _cachedToken;
    private DateTime _tokenExpiry = DateTime.MinValue;

    public NotificationPushServiceV1(
        IOptions<FirebaseSettings> settings,
        IDeviceTokenService deviceTokenService,
        ILogger<NotificationPushServiceV1> logger)
    {
        _settings = settings.Value;
        _deviceTokenService = deviceTokenService;
        _logger = logger;
    }

    private async Task<string> GetAccessTokenAsync()
    {
        // Return cached token if still valid
        if (!string.IsNullOrEmpty(_cachedToken) && DateTime.UtcNow < _tokenExpiry.AddMinutes(-1))
        {
            return _cachedToken;
        }

        try
        {
            _credential ??= GoogleCredential.FromJson(_settings.ServiceAccountJson)
                .CreateScoped("https://www.googleapis.com/auth/firebase.messaging");

            if (_credential == null)
            {
                _logger.LogError("Failed to create credential from JSON");
                return string.Empty;
            }

            // Get the underlying service account credential to fetch token
            var serviceAccountCredential = _credential.UnderlyingCredential as ServiceAccountCredential;
            if (serviceAccountCredential == null)
            {
                _logger.LogError("Failed to extract ServiceAccountCredential from GoogleCredential");
                return string.Empty;
            }

            var token = await serviceAccountCredential.GetAccessTokenForRequestAsync();
            _cachedToken = token;
            _tokenExpiry = DateTime.UtcNow.AddSeconds(3600); // Tokens valid for 1 hour
            return token;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to obtain access token for FCM");
            return string.Empty;
        }
    }

    public async Task SendAsync(UserNotification notification)
    {
        if (string.IsNullOrWhiteSpace(_settings.ProjectId) ||
            string.IsNullOrWhiteSpace(_settings.ServiceAccountJson))
        {
            _logger.LogWarning("Firebase settings are missing. Push skipped.");
            return;
        }

        var tokens = await _deviceTokenService.GetActiveTokensAsync(notification.UserId);
        if (tokens.Count == 0)
        {
            _logger.LogDebug("No active tokens found for user {UserId}", notification.UserId);
            return;
        }

        var accessToken = await GetAccessTokenAsync();
        if (string.IsNullOrEmpty(accessToken))
        {
            _logger.LogError("Failed to get access token for FCM v1 API");
            return;
        }

        using var httpClient = new HttpClient();
        httpClient.DefaultRequestHeaders.Add("Authorization", $"Bearer {accessToken}");

        foreach (var token in tokens)
        {
            try
            {
                var message = new
                {
                    message = new
                    {
                        token = token.Token,
                        notification = new
                        {
                            title = notification.Title,
                            body = notification.Message
                        },
                        data = new
                        {
                            type = notification.Type,
                            actionUrl = notification.ActionUrl ?? string.Empty,
                            notificationId = notification.Id.ToString()
                        }
                    }
                };

                var url = $"https://fcm.googleapis.com/v1/projects/{_settings.ProjectId}/messages:send";
                var response = await httpClient.PostAsJsonAsync(url, message);

                if (!response.IsSuccessStatusCode)
                {
                    var errorBody = await response.Content.ReadAsStringAsync();
                    _logger.LogWarning(
                        "FCM v1 send failed. Status={Status} Body={Body}",
                        response.StatusCode,
                        errorBody);
                }
                else
                {
                    _logger.LogInformation(
                        "FCM v1 notification sent successfully to token {Token}",
                        token.Token);
                }
            }
            catch (Exception ex)
            {
                _logger.LogError(
                    ex,
                    "FCM v1 send failed with exception for token {Token}",
                    token.Token);
            }
        }
    }

    public async Task SendTestAsync(string userId, string title, string message)
    {
        if (string.IsNullOrWhiteSpace(_settings.ProjectId) ||
            string.IsNullOrWhiteSpace(_settings.ServiceAccountJson))
        {
            _logger.LogWarning("Firebase settings are missing. Test push skipped.");
            return;
        }

        var tokens = await _deviceTokenService.GetActiveTokensAsync(userId);
        if (tokens.Count == 0)
        {
            _logger.LogDebug("No active tokens found for user {UserId}", userId);
            return;
        }

        var accessToken = await GetAccessTokenAsync();
        if (string.IsNullOrEmpty(accessToken))
        {
            _logger.LogError("Failed to get access token for FCM v1 API");
            return;
        }

        using var httpClient = new HttpClient();
        httpClient.DefaultRequestHeaders.Add("Authorization", $"Bearer {accessToken}");

        foreach (var token in tokens)
        {
            try
            {
                var testMessage = new
                {
                    message = new
                    {
                        token = token.Token,
                        notification = new
                        {
                            title = title,
                            body = message
                        },
                        data = new
                        {
                            type = "test"
                        }
                    }
                };

                var url = $"https://fcm.googleapis.com/v1/projects/{_settings.ProjectId}/messages:send";
                var response = await httpClient.PostAsJsonAsync(url, testMessage);

                if (!response.IsSuccessStatusCode)
                {
                    var errorBody = await response.Content.ReadAsStringAsync();
                    _logger.LogWarning(
                        "FCM v1 test send failed. Status={Status} Body={Body}",
                        response.StatusCode,
                        errorBody);
                }
                else
                {
                    _logger.LogInformation("FCM v1 test notification sent successfully");
                }
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "FCM v1 test send failed with exception");
            }
        }
    }
}

