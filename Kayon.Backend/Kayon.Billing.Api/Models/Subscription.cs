using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace Kayon.Billing.Api.Models;

/// <summary>
/// Représente l'abonnement d'un client à un plan.
/// Gestion du cycle de facturation (dates de début/fin), quantités, et liaison Stripe.
/// Génère des paiements automatiques récurrents.
/// </summary>
public class Subscription
{
    /// <summary>Identifiant unique MongoDB</summary>
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string Id { get; set; } = string.Empty;

    /// <summary>ID du client abonné</summary>
    public string CustomerId { get; set; } = string.Empty;
    
    /// <summary>ID du plan souscrit</summary>
    public string PlanId { get; set; } = string.Empty;
    
    /// <summary>Quantité (ex: 5 si 5 utilisateurs, par défaut 1)</summary>
    public int Quantity { get; set; } = 1;
    
    /// <summary>Statut: Active (en cours), Paused (en pause), Canceled (ésilée), etc.</summary>
    public SubscriptionStatus Status { get; set; } = SubscriptionStatus.Active;
    
    /// <summary>Début de la période de facturation actuelle</summary>
    public DateTime CurrentPeriodStartUtc { get; set; } = DateTime.UtcNow;
    
    /// <summary>Fin de la période de facturation actuelle (prochain renouvellement)</summary>
    public DateTime CurrentPeriodEndUtc { get; set; } = DateTime.UtcNow.AddMonths(1);
    
    /// <summary>ID de l'abonnement Stripe (référence chez le provider)</summary>
    public string ProviderSubscriptionId { get; set; } = string.Empty;
    
    /// <summary>Timestamp UTC de création</summary>
    public DateTime CreatedAtUtc { get; set; } = DateTime.UtcNow;
    
    /// <summary>Timestamp UTC de dernière mise à jour</summary>
    public DateTime UpdatedAtUtc { get; set; } = DateTime.UtcNow;
}
