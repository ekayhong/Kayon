using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace Kayon.Api.Models;

public class BillingEvent
{
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string Id { get; set; } = string.Empty;

    public string EventType { get; set; } = string.Empty; // e.g., "billing.donation.succeeded"
    public string RoutingKey { get; set; } = string.Empty;
    public string DonationId { get; set; } = string.Empty;
    public string? UserId { get; set; }
    public string? CustomerEmail { get; set; }
    public long AmountMinor { get; set; }
    public string Currency { get; set; } = "eur";
    
    [BsonElement("payload")]
    public BsonDocument Payload { get; set; } = new();
    
    public DateTime PublishedAtUtc { get; set; }
    public DateTime? ConsumedAtUtc { get; set; }
    public string Status { get; set; } = "published"; // published, consumed, failed
    public string? ErrorMessage { get; set; }
}
