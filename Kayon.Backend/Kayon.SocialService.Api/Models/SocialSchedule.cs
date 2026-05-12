using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace Kayon.SocialService.Api.Models;

[BsonIgnoreExtraElements]
public class SocialSchedule
{
    [BsonElement("campaignId")]
    [BsonRepresentation(BsonType.ObjectId)]
    [BsonIgnoreIfNull]
    public string? CampaignId { get; set; }

    [BsonElement("postPlanId")]
    [BsonRepresentation(BsonType.ObjectId)]
    [BsonIgnoreIfNull]
    public string? PostPlanId { get; set; }

    [BsonElement("startDate")]
    public DateTime StartDate { get; set; }

    [BsonElement("endDate")]
    [BsonIgnoreIfNull]
    public DateTime? EndDate { get; set; }

    [BsonElement("frequency")]
    [BsonRepresentation(BsonType.String)]
    public SocialScheduleFrequency Frequency { get; set; } = SocialScheduleFrequency.Once;

    [BsonElement("dayOfWeek")]
    public List<int> DayOfWeek { get; set; } = new();

    [BsonElement("timeOfDay")]
    public TimeSpan TimeOfDay { get; set; }

    [BsonElement("platforms")]
    public List<string> Platforms { get; set; } = new();

    [BsonElement("templateId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string TemplateId { get; set; } = string.Empty;
}
