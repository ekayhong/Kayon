using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace Kayon.Billing.Api.Models;

/// <summary>
/// Représente un paiement (transaction financière avec Stripe).
/// Stocké dans MongoDB, lié aux clients via CustomerId.
/// Statut mis à jour via les webhooks Stripe (succeeded, failed, etc.).
/// </summary>
public class Payment
{
    /// <summary>Identifiant unique MongoDB</summary>
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string Id { get; set; } = string.Empty;

    /// <summary>ID du client associé</summary>
    public string CustomerId { get; set; } = string.Empty;
    
    /// <summary>Montant en centimes (ex: 5000 pour 50,00 EUR)</summary>
    public long AmountMinor { get; set; }
    
    /// <summary>Code devise ISO</summary>
    public string Currency { get; set; } = "EUR";
    
    /// <summary>Statut du paiement: Pending, Succeeded, Failed</summary>
    public PaymentStatus Status { get; set; } = PaymentStatus.Pending;
    
    /// <summary>ID du Payment Intent Stripe (référence de paiement côté Stripe)</summary>
    public string ProviderPaymentIntentId { get; set; } = string.Empty;
    
    /// <summary>Timestamp UTC de création</summary>
    public DateTime CreatedAtUtc { get; set; } = DateTime.UtcNow;
    
    /// <summary>Timestamp UTC de dernière mise à jour</summary>
    public DateTime UpdatedAtUtc { get; set; } = DateTime.UtcNow;
}
