using System.Net.Http.Json;

namespace Kayon.BackOffice.Infrastructure.Http;

/// <summary>
/// Base class pour tous les services HTTP — gestion centralisée des erreurs et sérialisation.
/// </summary>
public abstract class BaseHttpService(IHttpClientFactory httpClientFactory)
{
    protected virtual string ClientName => "KayonApi";
    protected HttpClient Client => httpClientFactory.CreateClient(ClientName);

    protected async Task<T?> GetAsync<T>(string url, CancellationToken ct = default)
    {
        var response = await Client.GetAsync(url, ct);
        var rawJson = await response.Content.ReadAsStringAsync(ct);
        if (!response.IsSuccessStatusCode)
        {
            Console.WriteLine($"[DEBUG] ERREUR HTTP {(int)response.StatusCode} pour {url} : {rawJson}");
            response.EnsureSuccessStatusCode();
        }
        Console.WriteLine($"[DEBUG] Réponse brute pour {url}: {rawJson}");
        try
        {
            return System.Text.Json.JsonSerializer.Deserialize<T>(rawJson, new System.Text.Json.JsonSerializerOptions { PropertyNameCaseInsensitive = true });
        }
        catch (Exception ex)
        {
            Console.WriteLine($"[DEBUG] Erreur de désérialisation pour {url}: {ex.Message}");
            throw;
        }
    }

    protected async Task<T?> PostAsync<T>(string url, object body, CancellationToken ct = default)
    {
        var response = await Client.PostAsJsonAsync(url, body, ct);
        response.EnsureSuccessStatusCode();
        return await response.Content.ReadFromJsonAsync<T>(ct);
    }

    protected async Task<T?> PutAsync<T>(string url, object body, CancellationToken ct = default)
    {
        var response = await Client.PutAsJsonAsync(url, body, ct);
        response.EnsureSuccessStatusCode();
        return await response.Content.ReadFromJsonAsync<T>(ct);
    }

    protected async Task DeleteRequestAsync(string url, CancellationToken ct = default)
    {
        var response = await Client.DeleteAsync(url, ct);
        response.EnsureSuccessStatusCode();
    }
}
