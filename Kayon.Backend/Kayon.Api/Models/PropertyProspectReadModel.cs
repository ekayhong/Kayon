using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace Kayon.Api.Models;

[BsonIgnoreExtraElements]
public class PropertyProspectReadModel
{
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string PropertyId { get; set; } = string.Empty;

    [BsonElement("agencyId")]
    [BsonRepresentation(BsonType.ObjectId)]
    [BsonIgnoreIfNull]
    public string? AgencyId { get; set; }

    [BsonElement("potentialProspectsCount")]
    public int PotentialProspectsCount { get; set; }

    [BsonElement("updatedAt")]
    public DateTime UpdatedAt { get; set; }
}