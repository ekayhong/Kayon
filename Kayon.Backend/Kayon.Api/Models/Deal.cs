using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace Kayon.Api.Models;

public enum DealType
{
    Vente,
    Location,
    Achat
}

public enum DealStatus
{
    Prospect,
    Qualification,
    Visite,
    Negociation,
    OffreEnvoyee,
    OffreAcceptee,
    SousPromesse,
    Signature,
    Gagne,
    Perdu,
    Annule
}

public class Deal
{
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string Id { get; set; } = string.Empty;

    [BsonElement("agencyId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string AgencyId { get; set; } = string.Empty;

    [BsonElement("type")]
    public DealType Type { get; set; }

    [BsonElement("status")]
    public DealStatus Status { get; set; } = DealStatus.Prospect;

    [BsonElement("propertyId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? PropertyId { get; set; }

    [BsonElement("contactIds")]
    public List<string> ContactIds { get; set; } = new();

    [BsonElement("amount")]
    public decimal? Amount { get; set; }

    [BsonElement("commission")]
    public decimal? Commission { get; set; }

    [BsonElement("expectedCloseDate")]
    public DateTime? ExpectedCloseDate { get; set; }

    [BsonElement("actualCloseDate")]
    public DateTime? ActualCloseDate { get; set; }

    [BsonElement("notes")]
    public string? Notes { get; set; }

    [BsonElement("createdAt")]
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    [BsonElement("updatedAt")]
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    [BsonElement("createdBy")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string CreatedBy { get; set; } = string.Empty;

    [BsonElement("updatedBy")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? UpdatedBy { get; set; }
}
