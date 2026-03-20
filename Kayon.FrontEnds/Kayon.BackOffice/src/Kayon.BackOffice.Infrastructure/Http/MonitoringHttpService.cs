using Kayon.BackOffice.Application.DTOs;
using Kayon.BackOffice.Application.Interfaces;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;
using System.Text.Json;

namespace Kayon.BackOffice.Infrastructure.Http;

public class MonitoringHttpService(
    IHttpClientFactory httpClientFactory,
    IConfiguration configuration,
    ILogger<MonitoringHttpService> logger)
    : IMonitoringService
{
    private static readonly JsonSerializerOptions _jsonOptions = new() { PropertyNameCaseInsensitive = true };

    public async Task<GlobalHealthStatusDto> GetGlobalHealthAsync(CancellationToken ct = default)
    {
        var services = new[]
        {
            ("Kayon API",        configuration["HealthEndpoints:KayonApi"]),
            ("Billing API",      configuration["HealthEndpoints:BillingApi"]),
            ("Documents API",    configuration["HealthEndpoints:DocumentsApi"]),
            ("SocialService API",configuration["HealthEndpoints:SocialServiceApi"]),
            ("RabbitMQ",         configuration["HealthEndpoints:RabbitMQ"])
        };

        var results = new List<ServiceHealthDto>();
        var client = httpClientFactory.CreateClient(); // client anonyme, pas de JWT

        foreach (var (name, url) in services)
        {
            if (string.IsNullOrWhiteSpace(url)) continue;
            try
            {
                var json = await client.GetStringAsync(url, ct);
                using var doc = JsonDocument.Parse(json);
                var root = doc.RootElement;

                var status = root.GetProperty("status").GetString() ?? "Unknown";
                var totalDuration = ParseTimeSpanMs(root, "totalDuration");

                var entries = new List<HealthEntryDto>();
                if (root.TryGetProperty("entries", out var entriesElem))
                {
                    foreach (var entry in entriesElem.EnumerateArray())
                    {
                        entries.Add(new HealthEntryDto(
                            entry.GetProperty("name").GetString() ?? "",
                            entry.GetProperty("status").GetString() ?? "",
                            entry.TryGetProperty("description", out var desc) && desc.ValueKind != JsonValueKind.Null
                                ? desc.GetString()
                                : null,
                            TimeSpan.FromMilliseconds(ParseTimeSpanMs(entry, "duration"))
                        ));
                    }
                }

                results.Add(new ServiceHealthDto(name, status, entries, totalDuration));
            }
            catch (Exception ex)
            {
                logger.LogError(ex, "[Monitoring] Échec health check pour {ServiceName} ({Url}): {Error}", name, url, ex.Message);
                results.Add(new ServiceHealthDto(name, $"Unreachable: {ex.Message}", [], 0));
            }
        }

        return new GlobalHealthStatusDto(results);
    }

    // ASP.NET Core peut sérialiser TimeSpan comme string "00:00:00.123" ou objet {"ticks":...}
    private static double ParseTimeSpanMs(JsonElement element, string propertyName)
    {
        if (!element.TryGetProperty(propertyName, out var prop)) return 0;
        return prop.ValueKind switch
        {
            JsonValueKind.String => TimeSpan.TryParse(prop.GetString(), out var ts) ? ts.TotalMilliseconds : 0,
            JsonValueKind.Object when prop.TryGetProperty("ticks", out var ticks) => ticks.GetInt64() / 10000.0,
            JsonValueKind.Number => prop.GetDouble(),
            _ => 0
        };
    }
}
