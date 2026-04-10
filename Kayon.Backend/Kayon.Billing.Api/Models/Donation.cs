using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace Kayon.Billing.Api.Models;

/// <summary>
/// Représente un don (paiement unique ou abonnement récurrent).
/// Stocké dans MongoDB, lié aux paiements Stripe via les IDs de session/intent.
/// Génère des événements RabbitMQ lors de changement de statut.
/// </summary>
public class Donation
{
    /// <summary>Identifiant unique MongoDB</summary>
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string Id { get; set; } = string.Empty;

    /// <summary>Montant du don en centimes (ex: 2500 pour 25,00 EUR)</summary>
    public long AmountMinor { get; set; }
    
    /// <summary>Code devise ISO</summary>
    public string Currency { get; set; } = "EUR";
    
    /// <summary>Type de don: OneTime (unique) ou Recurring (abonnement)</summary>
    public DonationInterval Interval { get; set; } = DonationInterval.OneTime;
    
    /// <summary>Statut: Pending (en attente Stripe), Succeeded (succès), Failed (échoué)</summary>
    public DonationStatus Status { get; set; } = DonationStatus.Pending;
    
    /// <summary>ID utilisateur du donateur (nullable pour dons anonymes)</summary>
    public string? UserId { get; set; }
    
    /// <summary>Email du donateur</summary>
    public string? CustomerEmail { get; set; }
    
    /// <summary>ID de la session Stripe Checkout</summary>
    public string? ProviderSessionId { get; set; }
    
    /// <summary>ID du Payment Intent Stripe pour les paiements uniques</summary>
    public string? ProviderPaymentIntentId { get; set; }
    
    /// <summary>ID de l'abonnement Stripe pour les dons récurrents</summary>
    public string? ProviderSubscriptionId { get; set; }
    
    /// <summary>Timestamp UTC de création</summary>
    public DateTime CreatedAtUtc { get; set; } = DateTime.UtcNow;
    
    /// <summary>Timestamp UTC de dernière mise à jour</summary>
    public DateTime UpdatedAtUtc { get; set; } = DateTime.UtcNow;
}
