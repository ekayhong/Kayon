using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace Kayon.Billing.Api.Models;

/// <summary>
/// Représente un droit d'accès / feature d'un client.
/// Associé à un plan ou un client spécifique (ex: "api_calls_limit": 10000).
/// Permet de contrôler l'accès aux fonctionnalités en fonction du plan.
/// </summary>
public class Entitlement
{
    /// <summary>Identifiant unique MongoDB</summary>
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string Id { get; set; } = string.Empty;

    /// <summary>ID du client concerné</summary>
    public string CustomerId { get; set; } = string.Empty;
    
    /// <summary>Nom de la feature (ex: "unlimited_properties", "export_reports", "api_access")</summary>
    public string Feature { get; set; } = string.Empty;
    
    /// <summary>Limite quantitative (null = illimité, ex: 10000 appels API)</summary>
    public int? Limit { get; set; }
    
    /// <summary>Si False, la feature est désactivée (ex: accès révoqué)</summary>
    public bool Enabled { get; set; } = true;
    
    /// <summary>Timestamp UTC de dernière mise à jour</summary>
    public DateTime UpdatedAtUtc { get; set; } = DateTime.UtcNow;
}
