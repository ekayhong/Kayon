using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace Kayon.Api.Models;

public class UserTablePreference
{
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string Id { get; set; } = string.Empty;

    public string UserId { get; set; } = string.Empty;
    public string Scope { get; set; } = string.Empty;
    public string? AgencyId { get; set; }

    // Payload libre pour conserver la structure actuelle mobile.
    public BsonDocument Payload { get; set; } = new();

    public DateTime UpdatedAtUtc { get; set; } = DateTime.UtcNow;
}
