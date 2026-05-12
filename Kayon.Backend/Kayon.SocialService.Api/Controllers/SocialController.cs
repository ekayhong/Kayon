using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using MongoDB.Driver;
using Kayon.SocialService.Api.Configurations;
using Kayon.SocialService.Api.Models;
using System.Security.Claims;

namespace Kayon.SocialService.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class SocialController : ControllerBase
{
    private const string DefaultObjectId = "000000000000000000000000";
    private static readonly string[] DefaultHashtags = ["immobilier", "kayon", "agence"];
    private static readonly string[] DefaultCtaSuggestions = [
        "Contactez-nous en MP",
        "Visite disponible cette semaine",
        "Demandez le dossier complet"
    ];

    private readonly IMongoCollection<SocialPostPlan> _postPlans;
    private readonly IMongoCollection<SocialConnection> _connections;

    public SocialController(IMongoDatabase database)
    {
        _postPlans = database.GetCollection<SocialPostPlan>(SocialMongoCollections.SocialPostPlans);
        _connections = database.GetCollection<SocialConnection>(SocialMongoCollections.SocialConnections);
    }

    [HttpGet("feed")]
    public IActionResult GetFeed()
    {
        return Ok(new
        {
            message = "Social feed endpoint securise par JWT",
            user = User.Identity?.Name ?? "unknown",
            timestamp = DateTime.UtcNow
        });
    }

    [HttpGet("snapshot/{propertyId}")]
    public async Task<IActionResult> GetSnapshot([FromRoute] string propertyId)
    {
        var normalizedPropertyId = NormalizeObjectId(propertyId);

        var plans = await _postPlans
            .Find(x => x.PropertyId == normalizedPropertyId)
            .SortByDescending(x => x.ScheduledAt)
            .Limit(25)
            .ToListAsync();

        var posts = plans
            .SelectMany(plan => plan.Posts.Select((post, index) => new
            {
                id = $"{plan.Id ?? "plan"}-{index}",
                platform = NormalizeLower(post.Platform, "facebook"),
                text = post.Text,
                mediaUrl = post.MediaUrls.FirstOrDefault() ?? string.Empty,
                status = post.Status.ToString().ToLowerInvariant(),
                scheduledAt = plan.ScheduledAt
            }))
            .ToList();

        var activeConnections = await _connections.CountDocumentsAsync(x => x.IsActive);

        return Ok(new
        {
            property = new
            {
                propertyId,
                title = $"Bien {propertyId[..Math.Min(propertyId.Length, 8)]}",
                city = "N/A",
                priceLabel = "N/A",
                coverUrl = string.Empty
            },
            posts,
            activeConnections = (int)activeConnections
        });
    }

    [HttpPost("content/generate")]
    public IActionResult GenerateContent([FromBody] GenerateContentRequest request)
    {
        var type = NormalizeLower(request.Type, "post");
        var text = $"Nouveau bien disponible: {request.PropertyId}. {GetTypeHook(type)}";

        return Ok(new
        {
            propertyId = request.PropertyId,
            type,
            text,
            hashtags = DefaultHashtags,
            ctaSuggestions = DefaultCtaSuggestions,
            mediaUrls = Array.Empty<string>()
        });
    }

    [HttpPost("plans/schedule")]
    public async Task<IActionResult> SchedulePlan([FromBody] SchedulePlanRequest request)
    {
        var normalizedPropertyId = NormalizeObjectId(request.PropertyId);
        var normalizedAgencyId = NormalizeObjectId(GetAgencyIdFromClaims());
        var scheduledBy = NormalizeObjectId(GetUserIdFromClaims());
        var normalizedTemplateId = NormalizeObjectId(request.TemplateId);

        var plan = new SocialPostPlan
        {
            PropertyId = normalizedPropertyId,
            AgencyId = normalizedAgencyId,
            TemplateId = normalizedTemplateId,
            ScheduledBy = scheduledBy,
            Title = request.Title ?? "Publication planifiee",
            ScheduledAt = request.ScheduledAt.ToUniversalTime(),
            Status = SocialPostPlanStatus.Scheduled,
            Posts =
            [
                new SocialPostItem
                {
                    Platform = NormalizeLower(request.Platform, "facebook"),
                    ConnectionId = DefaultObjectId,
                    Text = request.Text ?? $"Publication planifiee pour {request.PropertyId}",
                    Hashtags = request.Hashtags ?? DefaultHashtags.ToList(),
                    Cta = request.Cta ?? DefaultCtaSuggestions[0],
                    MediaUrls = request.MediaUrls ?? [],
                    Status = SocialPostItemStatus.Scheduled
                }
            ],
            Schedules =
            [
                new SocialSchedule
                {
                    PostPlanId = null,
                    StartDate = request.ScheduledAt.ToUniversalTime(),
                    Frequency = SocialScheduleFrequency.Once,
                    Platforms = [NormalizeLower(request.Platform, "facebook")],
                    TemplateId = normalizedTemplateId
                }
            ],
            CreatedAt = DateTime.UtcNow,
            UpdatedAt = DateTime.UtcNow
        };

        await _postPlans.InsertOneAsync(plan);

        return Ok(new
        {
            id = plan.Id,
            propertyId = request.PropertyId,
            status = plan.Status.ToString().ToLowerInvariant(),
            scheduledAt = plan.ScheduledAt
        });
    }

    [HttpPost("plans/publish-now")]
    public async Task<IActionResult> PublishNow([FromBody] PublishNowRequest request)
    {
        var normalizedPropertyId = NormalizeObjectId(request.PropertyId);
        var now = DateTime.UtcNow;

        var plan = await _postPlans
            .Find(x => x.PropertyId == normalizedPropertyId)
            .SortByDescending(x => x.CreatedAt)
            .FirstOrDefaultAsync();

        if (plan is null)
        {
            return NotFound(new { message = "Aucun plan trouve pour ce bien" });
        }

        plan.ScheduledAt = now;
        plan.Status = SocialPostPlanStatus.Published;
        plan.UpdatedAt = now;

        foreach (var post in plan.Posts)
        {
            post.Status = SocialPostItemStatus.Published;
            post.PublishedAt = now;
        }

        await _postPlans.ReplaceOneAsync(x => x.Id == plan.Id, plan);

        return Ok(new
        {
            id = plan.Id,
            propertyId = request.PropertyId,
            status = "published",
            publishedAt = now
        });
    }

    [HttpGet("calendar")]
    public async Task<IActionResult> GetCalendar([FromQuery] DateTime from, [FromQuery] DateTime to)
    {
        var start = from.ToUniversalTime();
        var end = to.ToUniversalTime();

        var plans = await _postPlans
            .Find(x => x.ScheduledAt >= start && x.ScheduledAt <= end)
            .SortBy(x => x.ScheduledAt)
            .ToListAsync();

        var items = plans.Select(plan => new
        {
            id = plan.Id,
            title = string.IsNullOrWhiteSpace(plan.Title) ? "Post" : plan.Title,
            imageUrl = plan.Posts.FirstOrDefault()?.MediaUrls.FirstOrDefault() ?? string.Empty,
            platform = NormalizeLower(plan.Posts.FirstOrDefault()?.Platform, "facebook"),
            status = plan.Status.ToString().ToLowerInvariant(),
            startAt = plan.ScheduledAt
        });

        return Ok(items);
    }

    [HttpPatch("calendar/{itemId}/move")]
    public async Task<IActionResult> MoveCalendarItem([FromRoute] string itemId, [FromBody] MoveCalendarItemRequest request)
    {
        var plan = await _postPlans.Find(x => x.Id == itemId).FirstOrDefaultAsync();
        if (plan is null)
        {
            return NotFound(new { message = "Element calendrier introuvable" });
        }

        var newDate = request.NewDate.ToUniversalTime();
        plan.ScheduledAt = newDate;
        plan.UpdatedAt = DateTime.UtcNow;

        if (plan.Status == SocialPostPlanStatus.Published)
        {
            plan.Status = SocialPostPlanStatus.Scheduled;
        }

        foreach (var post in plan.Posts)
        {
            post.Platform = NormalizeLower(request.Platform, post.Platform);
            post.Status = SocialPostItemStatus.Scheduled;
        }

        await _postPlans.ReplaceOneAsync(x => x.Id == itemId, plan);

        return Ok(new
        {
            id = itemId,
            startAt = newDate,
            platform = NormalizeLower(request.Platform, plan.Posts.FirstOrDefault()?.Platform),
            status = "scheduled"
        });
    }

    [HttpGet("admin/ping")]
    [AllowAnonymous]
    public IActionResult AdminPing()
    {
        return Ok(new
        {
            message = "Endpoint admin protege par X-Super-Admin-Key",
            timestamp = DateTime.UtcNow
        });
    }

    private static string NormalizeLower(string? value, string? fallback = null)
    {
        var raw = string.IsNullOrWhiteSpace(value) ? fallback : value;
        return string.IsNullOrWhiteSpace(raw) ? "" : raw.Trim().ToLowerInvariant();
    }

    private static string NormalizeObjectId(string? value)
    {
        if (!string.IsNullOrWhiteSpace(value) && MongoDB.Bson.ObjectId.TryParse(value, out _))
        {
            return value;
        }

        return DefaultObjectId;
    }

    private string? GetAgencyIdFromClaims()
    {
        return User.FindFirst("agencyId")?.Value
            ?? User.FindFirst("agency_id")?.Value;
    }

    private string? GetUserIdFromClaims()
    {
        return User.FindFirst(ClaimTypes.NameIdentifier)?.Value
            ?? User.FindFirst("sub")?.Value
            ?? User.Identity?.Name;
    }

    private static string GetTypeHook(string type)
    {
        return type switch
        {
            "story" => "Format story optimise pour une diffusion rapide.",
            "reel" => "Format reel recommande pour augmenter la portee.",
            "carousel" => "Format carousel ideal pour presenter plusieurs visuels.",
            _ => "Publication prete a diffuser sur vos reseaux."
        };
    }

    public sealed record GenerateContentRequest(string PropertyId, string Type);

    public sealed record SchedulePlanRequest(
        string PropertyId,
        DateTime ScheduledAt,
        string? Title,
        string? Text,
        string? Platform,
        string? Cta,
        string? TemplateId,
        List<string>? Hashtags,
        List<string>? MediaUrls);

    public sealed record PublishNowRequest(string PropertyId);

    public sealed record MoveCalendarItemRequest(DateTime NewDate, string Platform);
}
