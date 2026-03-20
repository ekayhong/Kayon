using Microsoft.AspNetCore.Components.Authorization;
using System.Security.Claims;
using System.Text.Json;

namespace Kayon.BackOffice.Infrastructure.Auth;

public class SuperAdminAuthStateProvider(AuthStateStore store) : AuthenticationStateProvider
{
    private static readonly AuthenticationState Anonymous = new(new ClaimsPrincipal(new ClaimsIdentity()));

    public override Task<AuthenticationState> GetAuthenticationStateAsync()
    {
        if (!store.IsAuthenticated || store.Token is null)
            return Task.FromResult(Anonymous);

        var claims = ParseClaimsFromJwt(store.Token);
        var expiry = claims.FirstOrDefault(c => c.Type == "exp");
        if (expiry is not null)
        {
            var expiryDate = DateTimeOffset.FromUnixTimeSeconds(long.Parse(expiry.Value));
            if (expiryDate <= DateTimeOffset.UtcNow)
            {
                store.Clear();
                return Task.FromResult(Anonymous);
            }
        }

        var identity = new ClaimsIdentity(claims, "jwt");
        return Task.FromResult(new AuthenticationState(new ClaimsPrincipal(identity)));
    }

    public void NotifyAuthStateChanged()
        => NotifyAuthenticationStateChanged(GetAuthenticationStateAsync());

    private static IEnumerable<Claim> ParseClaimsFromJwt(string jwt)
    {
        var payload = jwt.Split('.')[1];
        var padded = (payload.Length % 4) switch
        {
            2 => payload + "==",
            3 => payload + "=",
            _ => payload
        };
        var jsonBytes = Convert.FromBase64String(padded);
        var keyValuePairs = JsonSerializer.Deserialize<Dictionary<string, JsonElement>>(jsonBytes);
        if (keyValuePairs is null) return [];

        var claims = new List<Claim>();
        foreach (var kvp in keyValuePairs)
        {
            if (kvp.Value.ValueKind == JsonValueKind.Array)
                foreach (var item in kvp.Value.EnumerateArray())
                    claims.Add(new Claim(kvp.Key, item.GetString() ?? item.ToString()));
            else
                claims.Add(new Claim(kvp.Key, kvp.Value.ValueKind == JsonValueKind.Number 
                    ? kvp.Value.GetRawText() 
                    : kvp.Value.GetString() ?? kvp.Value.ToString()));
        }
        return claims;
    }
}
