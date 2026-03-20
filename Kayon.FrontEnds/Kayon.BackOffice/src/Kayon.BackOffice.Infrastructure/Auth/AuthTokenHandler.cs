using System.Net.Http.Headers;

namespace Kayon.BackOffice.Infrastructure.Auth;

public class AuthTokenHandler(AuthStateStore store) : DelegatingHandler
{
    protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken ct)
    {
        if (!string.IsNullOrEmpty(store.Token))
        {
            request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", store.Token);
            Console.WriteLine($"[DEBUG] Token envoyé dans Authorization: Bearer {store.Token}");
        }
        else
        {
            Console.WriteLine("[DEBUG] Aucun token JWT trouvé dans AuthStateStore pour cette requête protégée.");
        }
        return base.SendAsync(request, ct);
    }
}
