using Kayon.BackOffice.Application.Interfaces;
using Microsoft.AspNetCore.Components;
using Microsoft.Extensions.Configuration;
using Microsoft.JSInterop;
using System.Net.Http.Json;
using System.Text.Json.Serialization;

namespace Kayon.BackOffice.Infrastructure.Auth;

file record ApiResponse<T>(
    [property: JsonPropertyName("success")] bool Success,
    [property: JsonPropertyName("data")] T? Data
);

file record LoginData(
    [property: JsonPropertyName("accessToken")] string AccessToken,
    [property: JsonPropertyName("user")] LoginUser User
);

file record LoginUser(
    [property: JsonPropertyName("email")] string Email,
    [property: JsonPropertyName("role")] string Role
);

public class JwtAuthService(
    IHttpClientFactory httpClientFactory,
    AuthStateStore store,
    IJSRuntime js,
    IConfiguration configuration) : IAuthService
{
    private readonly HttpClient _client = httpClientFactory.CreateClient("KayonApiAnon");
    private readonly string _backOfficeKey = configuration["BackOfficeApiKey"] ?? string.Empty;

    public async Task<LoginResult?> LoginAsync(LoginRequest request, CancellationToken ct = default)
    {
        using var req = new HttpRequestMessage(HttpMethod.Post, "api/auth/backoffice-login");
        req.Headers.Add("X-BackOffice-Key", _backOfficeKey);
        req.Content = JsonContent.Create(new { request.Email, request.Password });

        var response = await _client.SendAsync(req, ct);
        if (!response.IsSuccessStatusCode) return null;

        var envelope = await response.Content.ReadFromJsonAsync<ApiResponse<LoginData>>(ct);
        if (envelope is null || !envelope.Success || envelope.Data is null) return null;

        var token = envelope.Data.AccessToken;
        var email = envelope.Data.User.Email;
        var role  = envelope.Data.User.Role.ToLowerInvariant();

        store.SetToken(token);

        try { await js.InvokeVoidAsync("kayonAuth.saveToken", token); }
        catch { /* JS non disponible (prerender) */ }

        return new LoginResult(token, email, role);
    }

    public async Task LogoutAsync()
    {
        store.Clear();
        try { await js.InvokeVoidAsync("kayonAuth.clearToken"); }
        catch { /* JS non disponible */ }
    }

    public Task<bool> IsAuthenticatedAsync()
        => Task.FromResult(store.IsAuthenticated);
}
