using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace Kayon.SocialService.Api.Models;

[BsonIgnoreExtraElements]
public class SocialAnalytics
{
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? Id { get; set; }

    [BsonElement("propertyId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string PropertyId { get; set; } = string.Empty;

    [BsonElement("postItemId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string PostItemId { get; set; } = string.Empty;

    [BsonElement("agencyId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string AgencyId { get; set; } = string.Empty;

    [BsonElement("platform")]
    public string Platform { get; set; } = string.Empty;

    [BsonElement("period")]
    public string Period { get; set; } = string.Empty;

    [BsonElement("metrics")]
    public SocialAnalyticsMetrics Metrics { get; set; } = new();

    [BsonElement("createdAt")]
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}

[BsonIgnoreExtraElements]
public class SocialAnalyticsMetrics
{
    [BsonElement("impressions")]
    public long Impressions { get; set; }

    [BsonElement("reach")]
    public long Reach { get; set; }

    [BsonElement("clicks")]
    public long Clicks { get; set; }

    [BsonElement("engagementRate")]
    public decimal EngagementRate { get; set; }

    [BsonElement("leads")]
    public long Leads { get; set; }

    [BsonElement("extra")]
    public BsonDocument Extra { get; set; } = new();
}
