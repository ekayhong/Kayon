using Microsoft.AspNetCore.Mvc;
using System.Net.Http.Headers;
using System.Text.Json;
using Azure.Identity;
using Azure.Core;
using MongoDB.Driver;
using MongoDB.Bson;
using Microsoft.AspNetCore.Authorization;

namespace Kayon.Api.Controllers;

[ApiController]
[Route("api/logs")]
public class LogsController(
    IConfiguration configuration,
    IHttpClientFactory httpClientFactory,
    Kayon.Api.Logging.InMemoryLogSink inMemoryLogSink,
    ILogger<LogsController> logger,
    IMongoDatabase mongoDatabase) : ControllerBase
{
    [HttpGet]
    public async Task<IActionResult> GetLogs(
        [FromQuery] string? source = null,
        [FromQuery] string? level = null,
        [FromQuery] string? search = null,
        [FromQuery] int take = 100)
    {
        var connectionString = configuration["ApplicationInsights:ConnectionString"];
        var configuredAppId = configuration["ApplicationInsights:AppId"];
        var appId = ResolveAppId(connectionString, configuredAppId);
        var tenantId = configuration["ApplicationInsights:TenantId"];
        var clientId = configuration["ApplicationInsights:ClientId"];
        var clientSecret = configuration["ApplicationInsights:ClientSecret"];

        // App Insights doit être configuré (AppId obligatoire)
        var appInsightsConfigured = !string.IsNullOrWhiteSpace(appId) && !appId.StartsWith("REPLACE_ME");

        // Log du mode d'authentification
        var useManagedIdentity = string.IsNullOrWhiteSpace(clientId) || string.IsNullOrWhiteSpace(clientSecret);
        logger.LogInformation("[LogsController] AppInsights config: AppId={AppId}, TenantId={TenantId}, ClientId={ClientId}, ClientSecret set={ClientSecretSet}, Mode={Mode}",
            appId,
            string.IsNullOrWhiteSpace(tenantId) ? "<empty>" : "<set>",
            string.IsNullOrWhiteSpace(clientId) ? "<empty>" : "<set>",
            !string.IsNullOrWhiteSpace(clientSecret),
            useManagedIdentity ? "ManagedIdentity" : "ClientSecret");

        if (!appInsightsConfigured)
        {
            var entries = inMemoryLogSink.GetLast(Math.Clamp(take, 1, 500));
            var filtered = entries
                .Where(e => string.IsNullOrEmpty(level) || e.Level.Equals(level, StringComparison.OrdinalIgnoreCase))
                .Where(e => string.IsNullOrEmpty(search) || e.Message.Contains(search, StringComparison.OrdinalIgnoreCase))
                .Select(e => new
                {
                    timestamp = e.Timestamp,
                    level     = e.Level,
                    message   = e.Message,
                    source    = e.Category ?? "",
                });
            return Ok(new { configured = false, inMemory = true, logs = filtered });
        }

        try
        {
            // Si ClientId/ClientSecret sont présents, on les utilise (mode legacy/local). Sinon, Managed Identity Azure
            if (!useManagedIdentity)
            {
                if (string.IsNullOrWhiteSpace(tenantId))
                    return StatusCode(500, new { error = "ApplicationInsights:TenantId n'est pas configuré" });

                var token = await GetTokenAsync(tenantId, clientId, clientSecret);
                var query = BuildQuery(source, level, search, Math.Clamp(take, 1, 500));
                var url   = $"https://api.applicationinsights.io/v1/apps/{appId}/query?query={Uri.EscapeDataString(query)}";

                var client = httpClientFactory.CreateClient();
                client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", token);

                var response = await client.GetAsync(url);
                var body = await response.Content.ReadAsStringAsync();

                if (!response.IsSuccessStatusCode)
                {
                    logger.LogError("App Insights {Status}: {Body}", (int)response.StatusCode, body);
                    return StatusCode((int)response.StatusCode, new { error = $"App Insights {(int)response.StatusCode}: {body}" });
                }

                return Ok(new { configured = true, logs = ParseLogs(body) });
            }
            else
            {
                // Mode Managed Identity Azure
                var token = await GetTokenAsync(null, null, null);
                var query = BuildQuery(source, level, search, Math.Clamp(take, 1, 500));
                var url   = $"https://api.applicationinsights.io/v1/apps/{appId}/query?query={Uri.EscapeDataString(query)}";

                var client = httpClientFactory.CreateClient();
                client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", token);

                var response = await client.GetAsync(url);
                var body = await response.Content.ReadAsStringAsync();

                if (!response.IsSuccessStatusCode)
                {
                    logger.LogError("App Insights {Status}: {Body}", (int)response.StatusCode, body);
                    return StatusCode((int)response.StatusCode, new { error = $"App Insights {(int)response.StatusCode}: {body}" });
                }

                return Ok(new { configured = true, logs = ParseLogs(body) });
            }
        }
        catch (Exception ex)
        {
            logger.LogError(ex, "Erreur logs App Insights");
            return StatusCode(500, new { error = ex.Message, detail = ex.InnerException?.Message });
        }
    }

    private static string? ResolveAppId(string? connectionString, string? configuredAppId)
    {
        if (!string.IsNullOrWhiteSpace(connectionString))
        {
            foreach (var segment in connectionString.Split(';', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries))
            {
                var parts = segment.Split('=', 2, StringSplitOptions.TrimEntries);
                if (parts.Length == 2 && parts[0].Equals("ApplicationId", StringComparison.OrdinalIgnoreCase))
                {
                    var applicationId = parts[1].Trim();
                    if (!string.IsNullOrWhiteSpace(applicationId))
                    {
                        return applicationId;
                    }
                }
            }
        }

        return configuredAppId?.Trim();
    }

    private async Task<string> GetTokenAsync(string? tenantId, string? clientId, string? clientSecret)
    {
        if (!string.IsNullOrWhiteSpace(clientId) && !string.IsNullOrWhiteSpace(clientSecret))
        {
            if (string.IsNullOrWhiteSpace(tenantId))
                throw new ArgumentNullException(nameof(tenantId), "tenantId ne doit pas être null ou vide");

            var client = httpClientFactory.CreateClient();
            var resp = await client.PostAsync(
                $"https://login.microsoftonline.com/{tenantId}/oauth2/v2.0/token",
                new FormUrlEncodedContent(new Dictionary<string, string>
                {
                    ["grant_type"]    = "client_credentials",
                    ["client_id"]     = clientId!,
                    ["client_secret"] = clientSecret!,
                    ["scope"]         = "https://api.applicationinsights.io/.default",
                }));

            var body = await resp.Content.ReadAsStringAsync();
            if (!resp.IsSuccessStatusCode)
                throw new Exception($"Token OAuth2 échoué ({(int)resp.StatusCode}): {body}");

            using var doc = JsonDocument.Parse(body);
            return doc.RootElement.GetProperty("access_token").GetString()!;
        }
        else
        {
            // Mode Managed Identity (Azure)
            var credential = new DefaultAzureCredential();
            var token = await credential.GetTokenAsync(
                new TokenRequestContext(new[] { "https://api.applicationinsights.io/.default" }));
            return token.Token;
        }
    }

    private static string BuildQuery(string? source, string? level, string? search, int take)
    {
        var filters = new List<string>();

        if (!string.IsNullOrWhiteSpace(source))
        {
            if (source == "mongodb")
                filters.Add("(message contains '[MongoDB]' or message contains 'MongoDB')");
            else if (source == "kayon-functions-purge")
                filters.Add("(customDimensions.SourceContext contains 'Function.PurgePendingUsersFunction' or customDimensions.SourceContext startswith 'Kayon.Functions.Isolated' or message contains 'PurgePendingUsersFunction')");
            else
            {
                var nsMap = new Dictionary<string, string>
                {
                    ["kayon-api"]       = "Kayon.Api",
                    ["kayon-billing"]   = "Kayon.Billing",
                    ["kayon-documents"] = "Kayon.Documents",
                    ["kayon-social"]    = "Kayon.SocialService",
                };
                if (nsMap.TryGetValue(source, out var ns))
                {
                    // Supporte à la fois les logs applicatifs (SourceContext) et les logs infra (cloud_RoleName).
                    filters.Add($"(tolower(cloud_RoleName) startswith '{source.ToLowerInvariant()}' or tostring(customDimensions.SourceContext) startswith '{ns}')");
                }
            }
        }

        if (!string.IsNullOrWhiteSpace(level))
            filters.Add($"severityLevel == {SeverityLevel(level)}");

        if (!string.IsNullOrWhiteSpace(search))
            filters.Add($"message contains '{search.Replace("'", "\\'")}'");

        var where = filters.Count > 0 ? $"| where {string.Join(" and ", filters)}" : "";
        return $"traces {where} | project timestamp, severityLevel, message, iff(isempty(tostring(customDimensions.SourceContext)), cloud_RoleName, tostring(customDimensions.SourceContext)) | order by timestamp desc | take {take}";
    }

    private static int SeverityLevel(string level) => level switch
    {
        "Information" => 1,
        "Warning"     => 2,
        "Error"       => 3,
        "Critical"    => 4,
        _             => 0,
    };

    private static string SeverityName(int level) => level switch
    {
        0 => "Verbose",
        1 => "Information",
        2 => "Warning",
        3 => "Error",
        4 => "Critical",
        _ => "Information",
    };

    private List<object> ParseLogs(string json)
    {
        var result = new List<object>();
        try
        {
            using var doc = JsonDocument.Parse(json);
            var rows = doc.RootElement.GetProperty("tables")[0].GetProperty("rows");
            foreach (var row in rows.EnumerateArray())
            {
                var cols = row.EnumerateArray().ToList();
                result.Add(new
                {
                    timestamp = cols.Count > 0 && cols[0].ValueKind != JsonValueKind.Null
                        ? cols[0].GetDateTime() : DateTime.UtcNow,
                    level = SeverityName(cols.Count > 1 && cols[1].ValueKind != JsonValueKind.Null
                        ? cols[1].GetInt32() : 1),
                    message = cols.Count > 2 && cols[2].ValueKind != JsonValueKind.Null
                        ? cols[2].GetString() ?? "" : "",
                    source = cols.Count > 3 && cols[3].ValueKind != JsonValueKind.Null
                        ? cols[3].GetString() ?? "" : "",
                });
            }
        }
        catch (Exception ex)
        {
            logger.LogError(ex, "Erreur parsing App Insights response");
        }
        return result;
    }

    /// <summary>
    /// Déclenche manuellement le purge des utilisateurs en attente expiré.
    /// Accessible uniquement aux administrateurs.
    /// </summary>
    [HttpPost("trigger-purge")]
    [Authorize]
    public async Task<IActionResult> TriggerPurge([FromQuery] int maxAgeHours = 24, [FromQuery] bool dryRun = false)
    {
        try
        {
            if (maxAgeHours <= 0)
                return BadRequest(new { success = false, error = "maxAgeHours doit être > 0" });

            var pendingUsersCollection = mongoDatabase.GetCollection<BsonDocument>("pendingUsers");
            var utcNow = DateTime.UtcNow;
            var threshold = utcNow.AddHours(-maxAgeHours);

            // Compatibilite: certains documents peuvent utiliser CreatedAt ou createdAt.
            var filter = Builders<BsonDocument>.Filter.Or(
                Builders<BsonDocument>.Filter.Lt("CreatedAt", threshold),
                Builders<BsonDocument>.Filter.Lt("createdAt", threshold));

            var totalPendingBefore = await pendingUsersCollection.CountDocumentsAsync(Builders<BsonDocument>.Filter.Empty);
            var eligibleBefore = await pendingUsersCollection.CountDocumentsAsync(filter);

            // Log de diagnostic
            logger.LogInformation(
                "[TriggerPurge] Diagnostic: utcNow={UtcNow}, maxAgeHours={MaxAgeHours}, threshold={Threshold}, totalPending={Total}, eligible={Eligible}, dryRun={DryRun}",
                utcNow.ToString("yyyy-MM-dd HH:mm:ss.fff"),
                maxAgeHours,
                threshold.ToString("yyyy-MM-dd HH:mm:ss.fff"),
                totalPendingBefore,
                eligibleBefore,
                dryRun);

            long deletedCount = 0;
            if (!dryRun)
            {
                var result = await pendingUsersCollection.DeleteManyAsync(filter);
                deletedCount = result.DeletedCount;
            }
            
            logger.LogInformation("Purge manuel déclenché: {DeletedCount} utilisateurs en attente supprimés, {Total} total, {Eligible} éligibles, seuil={Threshold:yyyy-MM-dd HH:mm:ss}, dryRun={DryRun}", 
                deletedCount, totalPendingBefore, eligibleBefore, threshold, dryRun);
            
            return Ok(new 
            { 
                success = true,
                message = dryRun 
                    ? $"[DRY RUN] {eligibleBefore} utilisateurs éligibles à la suppression (pas de suppression réelle)"
                    : $"{deletedCount} utilisateurs en attente supprimés",
                deletedCount = deletedCount,
                totalPendingBefore,
                eligibleBefore,
                utcNow = utcNow.ToString("yyyy-MM-dd HH:mm:ss.fff"),
                threshold = threshold.ToString("yyyy-MM-dd HH:mm:ss.fff"),
                maxAgeHours = maxAgeHours,
                dryRun = dryRun,
                collection = "pendingUsers"
            });
        }
        catch (Exception ex)
        {
            logger.LogError(ex, "Erreur lors du déclenchement manuel du purge");
            return StatusCode(500, new { success = false, error = ex.Message });
        }
    }
}
