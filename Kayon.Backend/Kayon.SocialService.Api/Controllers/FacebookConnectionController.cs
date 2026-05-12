using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using MongoDB.Driver;
using MongoDB.Bson;
using System.Text.Json;
using Kayon.SocialService.Api.Configurations;
using Kayon.SocialService.Api.Models;

namespace Kayon.SocialService.Api.Controllers;

/// <summary>
/// Option B — App Facebook unique Kayon (SaaS).
/// L'agence connecte sa Page via OAuth sur l'app Kayon.
/// App ID + Secret stockés dans appsettings, jamais exposés au client.
/// </summary>
[ApiController]
[Route("api/social/facebook")]
[Authorize]
public class FacebookConnectionController : ControllerBase
{
    private const string Platform = "facebook";

    private readonly IMongoCollection<SocialConnection> _connections;
    private readonly IHttpClientFactory _httpClientFactory;
    private readonly string _appId;
    private readonly string _appSecret;
    private readonly string _redirectUri;

    public FacebookConnectionController(
        IMongoDatabase database,
        IHttpClientFactory httpClientFactory,
        IConfiguration configuration)
    {
        _connections = database.GetCollection<SocialConnection>(SocialMongoCollections.SocialConnections);
        _httpClientFactory = httpClientFactory;

        var fb = configuration.GetSection("FacebookApp");
        _appId = fb["AppId"] ?? throw new InvalidOperationException("FacebookApp:AppId manquant dans appsettings.");
        _appSecret = fb["AppSecret"] ?? throw new InvalidOperationException("FacebookApp:AppSecret manquant dans appsettings.");
        _redirectUri = fb["RedirectUri"] ?? "https://kayon.app/oauth/facebook/callback";
    }

    // ─── GET config agence (sans tokens) ─────────────────────────────────────

    [HttpGet("config/{agencyId}")]
    public async Task<IActionResult> GetConfig([FromRoute] string agencyId)
    {
        var conn = await _connections
            .Find(x => x.AgencyId == agencyId && x.Platform == Platform)
            .FirstOrDefaultAsync();

        if (conn is null)
            return Ok(new FacebookConfigDto(null, null, null, false));

        var meta = conn.MetaData;
        return Ok(new FacebookConfigDto(
            PageId: meta.TryGetValue("pageId", out var pid) ? pid.AsString : null,
            PageName: meta.TryGetValue("pageName", out var pn) ? pn.AsString : null,
            PostTemplate: meta.TryGetValue("postTemplate", out var pt) ? pt.AsString : null,
            HasPageToken: !string.IsNullOrEmpty(conn.AccessToken),
            IsActive: conn.IsActive
        ));
    }

    // ─── GET OAuth URL à ouvrir dans le WebView ───────────────────────────────

    /// <summary>
    /// Retourne l'URL d'autorisation Facebook à ouvrir dans le WebView.
    /// L'agence n'a pas besoin de connaître l'App ID.
    /// </summary>
    [HttpGet("oauth/url")]
    public IActionResult GetOAuthUrl([FromQuery] string agencyId)
    {
        if (string.IsNullOrWhiteSpace(agencyId))
            return BadRequest(new { message = "agencyId requis." });

        // state = agencyId encodé pour retrouver l'agence au callback
        var state = Convert.ToBase64String(
            System.Text.Encoding.UTF8.GetBytes(agencyId));

        var url = "https://www.facebook.com/v19.0/dialog/oauth" +
            $"?client_id={Uri.EscapeDataString(_appId)}" +
            $"&redirect_uri={Uri.EscapeDataString(_redirectUri)}" +
            $"&scope=pages_manage_posts,pages_read_engagement,pages_show_list" +
            $"&response_type=code" +
            $"&state={Uri.EscapeDataString(state)}";

        return Ok(new { url, redirectUri = _redirectUri });
    }

    // ─── POST OAuth exchange (code → long-lived user token) ───────────────────

    [HttpPost("oauth/exchange")]
    public async Task<IActionResult> OAuthExchange([FromBody] OAuthExchangeRequest request)
    {
        if (string.IsNullOrWhiteSpace(request.Code) || string.IsNullOrWhiteSpace(request.AgencyId))
            return BadRequest(new { message = "Code et AgencyId requis." });

        try
        {
            var client = _httpClientFactory.CreateClient("graph");

            // Short-lived token
            var tokenUrl = "https://graph.facebook.com/v19.0/oauth/access_token" +
                $"?client_id={Uri.EscapeDataString(_appId)}" +
                $"&client_secret={Uri.EscapeDataString(_appSecret)}" +
                $"&redirect_uri={Uri.EscapeDataString(_redirectUri)}" +
                $"&code={Uri.EscapeDataString(request.Code)}";

            var tokenResp = await client.GetAsync(tokenUrl);
            var tokenBody = await tokenResp.Content.ReadAsStringAsync();
            var tokenJson = JsonDocument.Parse(tokenBody).RootElement;

            if (!tokenResp.IsSuccessStatusCode || tokenJson.TryGetProperty("error", out _))
                return BadRequest(new { message = "Échange OAuth échoué.", detail = tokenBody });

            var shortToken = tokenJson.GetProperty("access_token").GetString()!;

            // Long-lived token (~60 jours)
            var longUrl = "https://graph.facebook.com/v19.0/oauth/access_token" +
                $"?grant_type=fb_exchange_token" +
                $"&client_id={Uri.EscapeDataString(_appId)}" +
                $"&client_secret={Uri.EscapeDataString(_appSecret)}" +
                $"&fb_exchange_token={Uri.EscapeDataString(shortToken)}";

            var longResp = await client.GetAsync(longUrl);
            var longBody = await longResp.Content.ReadAsStringAsync();
            var longJson = JsonDocument.Parse(longBody).RootElement;

            if (!longResp.IsSuccessStatusCode || longJson.TryGetProperty("error", out _))
                return BadRequest(new { message = "Extension token échouée.", detail = longBody });

            var longToken = longJson.GetProperty("access_token").GetString()!;

            // Upsert connexion avec user token (temporaire, sera remplacé par page token)
            var existing = await _connections
                .Find(x => x.AgencyId == request.AgencyId && x.Platform == Platform)
                .FirstOrDefaultAsync();

            if (existing is null)
            {
                await _connections.InsertOneAsync(new SocialConnection
                {
                    AgencyId = request.AgencyId,
                    Platform = Platform,
                    ProfileId = string.Empty,
                    AccessToken = longToken,
                    IsActive = false,
                    MetaData = new BsonDocument()
                });
            }
            else
            {
                await _connections.UpdateOneAsync(
                    x => x.Id == existing.Id,
                    Builders<SocialConnection>.Update
                        .Set(x => x.AccessToken, longToken)
                        .Set(x => x.IsActive, false)
                        .Set(x => x.UpdatedAt, DateTime.UtcNow));
            }

            // Récupérer les pages accessibles directement
            var pagesUrl = $"https://graph.facebook.com/v19.0/me/accounts" +
                $"?access_token={Uri.EscapeDataString(longToken)}" +
                $"&fields=id,name,access_token,category";

            var pagesResp = await client.GetAsync(pagesUrl);
            var pagesBody = await pagesResp.Content.ReadAsStringAsync();
            var pagesJson = JsonDocument.Parse(pagesBody).RootElement;

            var pages = new List<object>();
            if (pagesJson.TryGetProperty("data", out var data))
            {
                foreach (var page in data.EnumerateArray())
                {
                    pages.Add(new
                    {
                        id = page.TryGetProperty("id", out var id) ? id.GetString() : null,
                        name = page.TryGetProperty("name", out var name) ? name.GetString() : null,
                        category = page.TryGetProperty("category", out var cat) ? cat.GetString() : null,
                        pageAccessToken = page.TryGetProperty("access_token", out var tok) ? tok.GetString() : null
                    });
                }
            }

            return Ok(new { success = true, pages });
        }
        catch (Exception ex)
        {
            return StatusCode(502, new { message = "Erreur Graph API.", detail = ex.Message });
        }
    }

    // ─── POST sauvegarder la page sélectionnée ────────────────────────────────

    [HttpPost("config")]
    public async Task<IActionResult> SaveConfig([FromBody] SaveFacebookConfigRequest request)
    {
        if (string.IsNullOrWhiteSpace(request.AgencyId) || string.IsNullOrWhiteSpace(request.PageId))
            return BadRequest(new { message = "AgencyId et PageId requis." });

        var existing = await _connections
            .Find(x => x.AgencyId == request.AgencyId && x.Platform == Platform)
            .FirstOrDefaultAsync();

        var meta = existing?.MetaData ?? new BsonDocument();
        meta["pageId"] = request.PageId;
        if (!string.IsNullOrWhiteSpace(request.PageName)) meta["pageName"] = request.PageName;
        if (request.PostTemplate is not null)
        {
            meta["postTemplate"] = request.PostTemplate.TextTemplate;
            meta["defaultCta"] = request.PostTemplate.DefaultCta ?? "Contactez-nous";
            meta["defaultHashtags"] = new BsonArray(
                (request.PostTemplate.Hashtags ?? ["immobilier"]).Select(h => new BsonString(h)));
        }

        if (existing is null)
        {
            var conn = new SocialConnection
            {
                AgencyId = request.AgencyId,
                Platform = Platform,
                ProfileId = request.PageId,
                AccessToken = request.PageAccessToken ?? string.Empty,
                IsActive = !string.IsNullOrWhiteSpace(request.PageAccessToken),
                MetaData = meta
            };
            await _connections.InsertOneAsync(conn);
            return Ok(new { id = conn.Id, message = "Configuration Facebook créée." });
        }
        else
        {
            var update = Builders<SocialConnection>.Update
                .Set(x => x.MetaData, meta)
                .Set(x => x.ProfileId, request.PageId)
                .Set(x => x.IsActive, !string.IsNullOrWhiteSpace(request.PageAccessToken ?? existing.AccessToken))
                .Set(x => x.UpdatedAt, DateTime.UtcNow);

            if (!string.IsNullOrWhiteSpace(request.PageAccessToken))
                update = update.Set(x => x.AccessToken, request.PageAccessToken);

            await _connections.UpdateOneAsync(x => x.Id == existing.Id, update);
            return Ok(new { id = existing.Id, message = "Configuration Facebook mise à jour." });
        }
    }

    // ─── GET check permissions ────────────────────────────────────────────────

    [HttpGet("check-permissions/{agencyId}")]
    public async Task<IActionResult> CheckPermissions([FromRoute] string agencyId)
    {
        var conn = await _connections
            .Find(x => x.AgencyId == agencyId && x.Platform == Platform)
            .FirstOrDefaultAsync();

        if (conn is null || string.IsNullOrEmpty(conn.AccessToken))
            return Ok(new PermissionsDto(false, false, false, false));

        try
        {
            var client = _httpClientFactory.CreateClient("graph");
            var url = $"https://graph.facebook.com/v19.0/me/permissions?access_token={Uri.EscapeDataString(conn.AccessToken)}";

            var response = await client.GetAsync(url);
            var body = await response.Content.ReadAsStringAsync();
            var json = JsonDocument.Parse(body).RootElement;

            if (!response.IsSuccessStatusCode || json.TryGetProperty("error", out _))
                return Ok(new PermissionsDto(false, false, false, false));

            var granted = new HashSet<string>();
            if (json.TryGetProperty("data", out var data))
            {
                foreach (var perm in data.EnumerateArray())
                {
                    if (perm.TryGetProperty("status", out var status) && status.GetString() == "granted"
                        && perm.TryGetProperty("permission", out var name))
                        granted.Add(name.GetString()!);
                }
            }

            return Ok(new PermissionsDto(
                AppValid: true, // app Kayon toujours valide
                PageConnected: conn.MetaData.TryGetValue("pageId", out _),
                ManagePosts: granted.Contains("pages_manage_posts"),
                ReadEngagement: granted.Contains("pages_read_engagement")
            ));
        }
        catch
        {
            return Ok(new PermissionsDto(false, false, false, false));
        }
    }

    // ─── POST test publication ────────────────────────────────────────────────

    [HttpPost("test-publish/{agencyId}")]
    public async Task<IActionResult> TestPublish([FromRoute] string agencyId)
    {
        var conn = await _connections
            .Find(x => x.AgencyId == agencyId && x.Platform == Platform && x.IsActive)
            .FirstOrDefaultAsync();

        if (conn is null) return BadRequest(new { message = "Aucune connexion Facebook active." });
        if (!conn.MetaData.TryGetValue("pageId", out var pageIdVal))
            return BadRequest(new { message = "Page ID manquant." });

        try
        {
            var client = _httpClientFactory.CreateClient("graph");
            var timestamp = DateTime.UtcNow.ToString("yyyy-MM-dd HH:mm:ss");
            var content = new FormUrlEncodedContent([
                new KeyValuePair<string, string>("message",
                    $"Test Kayon {timestamp} — Publication automatique depuis Kayon Immobilier."),
                new KeyValuePair<string, string>("access_token", conn.AccessToken)
            ]);

            var response = await client.PostAsync(
                $"https://graph.facebook.com/v19.0/{pageIdVal.AsString}/feed", content);
            var body = await response.Content.ReadAsStringAsync();
            var json = JsonDocument.Parse(body).RootElement;

            if (!response.IsSuccessStatusCode || json.TryGetProperty("error", out _))
                return BadRequest(new { message = "Publication test échouée.", detail = body });

            return Ok(new { success = true, postId = json.TryGetProperty("id", out var id) ? id.GetString() : null });
        }
        catch (Exception ex)
        {
            return StatusCode(502, new { message = "Erreur Graph API.", detail = ex.Message });
        }
    }

    // ─── GET OAuth callback (intercepté par le WebView Flutter) ──────────────

    [HttpGet("/oauth/facebook/callback")]
    [AllowAnonymous]
    public IActionResult OAuthCallback()
    {
        // Ce endpoint est intercepté par le WebView avant d'être chargé.
        // S'il est chargé (redirect navigateur), on retourne une page de fermeture.
        return Content("""
            <html><body>
            <p>Connexion Facebook en cours...</p>
            <script>window.close();</script>
            </body></html>
            """, "text/html");
    }

    // ─── DELETE config ────────────────────────────────────────────────────────

    [HttpDelete("config/{agencyId}")]
    public async Task<IActionResult> DeleteConfig([FromRoute] string agencyId)
    {
        await _connections.DeleteOneAsync(x => x.AgencyId == agencyId && x.Platform == Platform);
        return NoContent();
    }

    // ─── DTOs ─────────────────────────────────────────────────────────────────

    public sealed record FacebookConfigDto(
        string? PageId,
        string? PageName,
        string? PostTemplate,
        bool HasPageToken,
        bool IsActive = false);

    public sealed record PermissionsDto(
        bool AppValid,
        bool PageConnected,
        bool ManagePosts,
        bool ReadEngagement);

    public sealed record OAuthExchangeRequest(string Code, string AgencyId);

    public sealed record PostTemplateConfig(
        string TextTemplate,
        string? DefaultCta,
        List<string>? Hashtags);

    public sealed record SaveFacebookConfigRequest(
        string AgencyId,
        string PageId,
        string? PageName,
        string? PageAccessToken,
        PostTemplateConfig? PostTemplate);
}
