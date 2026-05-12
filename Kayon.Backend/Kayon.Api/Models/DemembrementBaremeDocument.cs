using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;
using Kayon.Api.Configurations;

namespace Kayon.Api.Models;

[BsonIgnoreExtraElements]
public class DemembrementBaremeDocument
{
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string Id { get; set; } = string.Empty;

    [BsonElement("name")]
    public string? Name { get; set; }

    [BsonElement("agencyId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? AgencyId { get; set; }

    [BsonElement("isActive")]
    public bool IsActive { get; set; } = true;

    [BsonElement("effectiveFrom")]
    public DateTime EffectiveFrom { get; set; } = DateTime.UtcNow;

    [BsonElement("lifeUsufructByAge")]
    public List<AgeBracket> LifeUsufructByAge { get; set; } = new();

    [BsonElement("fixedTermUsufructByYears")]
    public List<FixedTermBracket> FixedTermUsufructByYears { get; set; } = new();

    [BsonElement("defaultUsufructPercentage")]
    public decimal? DefaultUsufructPercentage { get; set; } = 50m;

    [BsonElement("updatedAt")]
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
}
