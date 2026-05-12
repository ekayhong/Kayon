using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace Kayon.SocialService.Api.Models;

[BsonIgnoreExtraElements]
public class SocialPostTemplate
{
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? Id { get; set; }

    [BsonElement("name")]
    public string Name { get; set; } = string.Empty;

    [BsonElement("type")]
    public string Type { get; set; } = string.Empty;

    [BsonElement("platforms")]
    public List<string> Platforms { get; set; } = new();

    [BsonElement("textTemplate")]
    public string TextTemplate { get; set; } = string.Empty;

    [BsonElement("hashtagTemplate")]
    public string HashtagTemplate { get; set; } = string.Empty;

    [BsonElement("ctaTemplate")]
    public string CtaTemplate { get; set; } = string.Empty;

    [BsonElement("defaultMediaSelection")]
    public string DefaultMediaSelection { get; set; } = string.Empty;
}
