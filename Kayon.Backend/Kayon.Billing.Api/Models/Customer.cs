using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace Kayon.Billing.Api.Models;

/// <summary>
/// Représente un client/locataire dans le système de facturation.
/// Relie un utilisateur Kayon (ExternalUserId) à un client Stripe (ProviderCustomerId).
/// Associé aux paiements, abonnements et droits d'accès.
/// </summary>
public class Customer
{
    /// <summary>Identifiant unique MongoDB</summary>
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string Id { get; set; } = string.Empty;

    /// <summary>ID du tenant/agence</summary>
    public string TenantId { get; set; } = string.Empty;
    
    /// <summary>ID utilisateur Kayon (référence croisée vers Kayon.Api)</summary>
    public string ExternalUserId { get; set; } = string.Empty;
    
    /// <summary>Email du client</summary>
    public string Email { get; set; } = string.Empty;
    
    /// <summary>ID du client Stripe (référence chez le provider de paiement)</summary>
    public string ProviderCustomerId { get; set; } = string.Empty;
    
    /// <summary>Timestamp UTC de création</summary>
    public DateTime CreatedAtUtc { get; set; } = DateTime.UtcNow;
}
