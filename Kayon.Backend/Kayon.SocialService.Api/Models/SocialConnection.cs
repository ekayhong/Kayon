using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace Kayon.SocialService.Api.Models;

[BsonIgnoreExtraElements]
public class SocialConnection
{
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? Id { get; set; }

    [BsonElement("agencyId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string AgencyId { get; set; } = string.Empty;

    [BsonElement("platform")]
    public string Platform { get; set; } = string.Empty;

    [BsonElement("profileId")]
    public string ProfileId { get; set; } = string.Empty;

    // Token stocke sous forme chiffree (jamais en clair)
    [BsonElement("accessToken")]
    public string AccessToken { get; set; } = string.Empty;

    [BsonElement("isActive")]
    public bool IsActive { get; set; } = true;

    [BsonElement("metaData")]
    public BsonDocument MetaData { get; set; } = new();

    [BsonElement("updatedAt")]
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
}
