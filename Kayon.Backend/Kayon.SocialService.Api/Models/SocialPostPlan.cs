using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace Kayon.SocialService.Api.Models;

[BsonIgnoreExtraElements]
public class SocialPostPlan
{
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? Id { get; set; }

    [BsonElement("propertyId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string PropertyId { get; set; } = string.Empty;

    [BsonElement("agencyId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string AgencyId { get; set; } = string.Empty;

    [BsonElement("templateId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string TemplateId { get; set; } = string.Empty;

    [BsonElement("campaignId")]
    [BsonRepresentation(BsonType.ObjectId)]
    [BsonIgnoreIfNull]
    public string? CampaignId { get; set; }

    [BsonElement("scheduledBy")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string ScheduledBy { get; set; } = string.Empty;

    [BsonElement("title")]
    public string Title { get; set; } = string.Empty;

    [BsonElement("scheduledAt")]
    public DateTime ScheduledAt { get; set; }

    [BsonElement("status")]
    [BsonRepresentation(BsonType.String)]
    public SocialPostPlanStatus Status { get; set; } = SocialPostPlanStatus.Draft;

    [BsonElement("posts")]
    public List<SocialPostItem> Posts { get; set; } = new();

    [BsonElement("schedules")]
    public List<SocialSchedule> Schedules { get; set; } = new();

    [BsonElement("createdAt")]
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    [BsonElement("updatedAt")]
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
}
