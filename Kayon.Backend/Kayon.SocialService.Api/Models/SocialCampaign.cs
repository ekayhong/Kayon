using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace Kayon.SocialService.Api.Models;

[BsonIgnoreExtraElements]
public class SocialCampaign
{
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? Id { get; set; }

    [BsonElement("name")]
    public string Name { get; set; } = string.Empty;

    [BsonElement("agencyId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string AgencyId { get; set; } = string.Empty;

    [BsonElement("type")]
    public string Type { get; set; } = string.Empty;

    [BsonElement("wellIds")]
    [BsonRepresentation(BsonType.ObjectId)]
    public List<string> WellIds { get; set; } = new();

    [BsonElement("templateId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string TemplateId { get; set; } = string.Empty;

    [BsonElement("schedule")]
    public List<SocialSchedule> Schedule { get; set; } = new();

    [BsonElement("postPlanIds")]
    [BsonRepresentation(BsonType.ObjectId)]
    public List<string> PostPlanIds { get; set; } = new();

    [BsonElement("status")]
    [BsonRepresentation(BsonType.String)]
    public SocialCampaignStatus Status { get; set; } = SocialCampaignStatus.Draft;

    [BsonElement("createdAt")]
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    [BsonElement("updatedAt")]
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
}
