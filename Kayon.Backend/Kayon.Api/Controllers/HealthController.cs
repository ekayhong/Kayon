using Microsoft.AspNetCore.Mvc;
using System.Text.Json;

namespace Kayon.Api.Controllers;

[ApiController]
[Route("api/health")]
public class HealthController(
    IConfiguration configuration,
    IHttpClientFactory httpClientFactory,
    ILogger<HealthController> logger) : ControllerBase
{
    private static readonly string[] ServiceKeys = ["Billing", "Documents", "Social"];

    // GET /api/health → health de l'API courante (appel local direct)
    [HttpGet]
    public async Task<IActionResult> GetApiHealth()
    {
        var port = configuration["ASPNETCORE_HTTP_PORTS"] ?? "8080";
        return await ProxyHealth($"http://localhost:{port}/health");
    }

    // GET /api/health/billing
    [HttpGet("billing")]
    public async Task<IActionResult> GetBillingHealth()
        => await ProxyHealth(GetServiceUrl("Billing"));

    // GET /api/health/documents
    [HttpGet("documents")]
    public async Task<IActionResult> GetDocumentsHealth()
        => await ProxyHealth(GetServiceUrl("Documents"));

    // GET /api/health/social
    [HttpGet("social")]
    public async Task<IActionResult> GetSocialHealth()
        => await ProxyHealth(GetServiceUrl("Social"));

    // GET /api/health/all → tous les services en une seule requête
    [HttpGet("all")]
    public async Task<IActionResult> GetAllHealth()
    {
        var tasks = new Dictionary<string, Task<object>>
        {
            ["api"]       = FetchHealth($"http://localhost:{configuration["ASPNETCORE_HTTP_PORTS"] ?? "8080"}/health"),
            ["billing"]   = FetchHealth(GetServiceUrl("Billing")),
            ["documents"] = FetchHealth(GetServiceUrl("Documents")),
        };

        await Task.WhenAll(tasks.Values);

        return Ok(tasks.ToDictionary(
            kv => kv.Key,
            kv => kv.Value.Result
        ));
    }

    private string GetServiceUrl(string service)
    {
        var url = configuration[$"Services:{service}:HealthUrl"];
        if (!string.IsNullOrWhiteSpace(url)) return url;

        // Fallback : URL prod Container Apps
        return service switch
        {
            "Billing"   => "https://kayon-billing.agreeablemushroom-a4831006.francecentral.azurecontainerapps.io/health",
            "Documents" => "https://kayon-documents.agreeablemushroom-a4831006.francecentral.azurecontainerapps.io/health",
            "Social"    => "https://kayon-social.agreeablemushroom-a4831006.francecentral.azurecontainerapps.io/health",
            _           => ""
        };
    }

    private async Task<IActionResult> ProxyHealth(string url)
    {
        var result = await FetchHealth(url);
        return Ok(result);
    }

    private async Task<object> FetchHealth(string url)
    {
        if (string.IsNullOrWhiteSpace(url))
            return new { status = "Unreachable", error = "URL non configurée", entries = new object[0] };

        var client = httpClientFactory.CreateClient();
        client.Timeout = TimeSpan.FromSeconds(10);

        try
        {
            var response = await client.GetAsync(url);
            var body = await response.Content.ReadAsStringAsync();

            try
            {
                using var doc = JsonDocument.Parse(body);
                var root = doc.RootElement;
                var status = root.TryGetProperty("status", out var s) ? s.GetString() ?? "Unknown" : "Unknown";

                var entries = new List<object>();
                if (root.TryGetProperty("entries", out var entriesEl))
                {
                    foreach (var entry in entriesEl.EnumerateObject())
                    {
                        entries.Add(new
                        {
                            name = entry.Name,
                            status = entry.Value.TryGetProperty("status", out var es) ? es.GetString() : "Unknown",
                            description = entry.Value.TryGetProperty("description", out var ed) && ed.ValueKind != JsonValueKind.Null
                                ? ed.GetString() : null,
                            duration = entry.Value.TryGetProperty("duration", out var dur) ? dur.GetString() : null,
                        });
                    }
                }

                return new { status, entries };
            }
            catch
            {
                return new
                {
                    status = response.IsSuccessStatusCode ? "Healthy" : "Unhealthy",
                    entries = new object[0]
                };
            }
        }
        catch (TaskCanceledException)
        {
            return new { status = "Unreachable", error = "Timeout (10s)", entries = new object[0] };
        }
        catch (Exception ex)
        {
            logger.LogWarning("Health check failed for {Url}: {Message}", url, ex.Message);
            return new { status = "Unreachable", error = ex.Message, entries = new object[0] };
        }
    }
}
