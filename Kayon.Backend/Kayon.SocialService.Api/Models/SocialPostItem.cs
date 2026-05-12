using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace Kayon.SocialService.Api.Models;

[BsonIgnoreExtraElements]
public class SocialPostItem
{
    [BsonElement("platform")]
    public string Platform { get; set; } = string.Empty;

    [BsonElement("connectionId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string ConnectionId { get; set; } = string.Empty;

    [BsonElement("text")]
    public string Text { get; set; } = string.Empty;

    [BsonElement("hashtags")]
    public List<string> Hashtags { get; set; } = new();

    [BsonElement("cta")]
    public string Cta { get; set; } = string.Empty;

    [BsonElement("mediaUrls")]
    public List<string> MediaUrls { get; set; } = new();

    [BsonElement("externalPostId")]
    [BsonIgnoreIfNull]
    public string? ExternalPostId { get; set; }

    [BsonElement("analyticsId")]
    [BsonRepresentation(BsonType.ObjectId)]
    [BsonIgnoreIfNull]
    public string? AnalyticsId { get; set; }

    [BsonElement("status")]
    [BsonRepresentation(BsonType.String)]
    public SocialPostItemStatus Status { get; set; } = SocialPostItemStatus.Draft;

    [BsonElement("stats")]
    public BsonDocument Stats { get; set; } = new();

    [BsonElement("publishedAt")]
    [BsonIgnoreIfNull]
    public DateTime? PublishedAt { get; set; }
}
