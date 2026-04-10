using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace Kayon.Billing.Api.Models;

/// <summary>
/// Enregistrement d'historique d'un événement système publié sur RabbitMQ.
/// Permet de tracer tous les événements billing (dons, paiements, etc.) avec leur statut de consommation.
/// Utilisé pour l'audit, le replay en cas de défaillance, et la conformité.
/// </summary>
public class BillingEvent
{
    /// <summary>Identifiant unique MongoDB</summary>
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string Id { get; set; } = string.Empty;

    /// <summary>Type d'événement (ex: "billing.donation.succeeded", "billing.donation.failed")</summary>
    public string EventType { get; set; } = string.Empty;
    
    /// <summary>Clé de routage RabbitMQ utilisée pour la publication</summary>
    public string RoutingKey { get; set; } = string.Empty;
    
    /// <summary>ID du don associé à cet événement</summary>
    public string DonationId { get; set; } = string.Empty;
    
    /// <summary>ID utilisateur (nullable si donation anonyme)</summary>
    public string? UserId { get; set; }
    
    /// <summary>Email du donateur/client</summary>
    public string? CustomerEmail { get; set; }
    
    /// <summary>Montant en centimes (ex: 2500 pour 25,00 EUR)</summary>
    public long AmountMinor { get; set; }
    
    /// <summary>Code devise (EUR, USD, etc.)</summary>
    public string Currency { get; set; } = "eur";
    
    /// <summary>Contenu complet de l'événement au format JSON/BSON</summary>
    [BsonElement("payload")]
    public BsonDocument Payload { get; set; } = new();
    
    /// <summary>Timestamp UTC de la publication de l'événement</summary>
    public DateTime PublishedAtUtc { get; set; } = DateTime.UtcNow;
    
    /// <summary>Timestamp UTC de la consommation (null si pas encore consommé)</summary>
    public DateTime? ConsumedAtUtc { get; set; }
    
    /// <summary>Statut: "published" (attente de consommation), "consumed" (traité), ou "failed" (erreur)</summary>
    public string Status { get; set; } = "published";
    
    /// <summary>Message d'erreur détaillé en cas d'échec</summary>
    public string? ErrorMessage { get; set; }
}
