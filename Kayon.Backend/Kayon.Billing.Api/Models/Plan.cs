using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace Kayon.Billing.Api.Models;

/// <summary>
/// Représente un plan d'abonnement (offre tarifaire).
/// Exemple: "Pro Monthly", "Enterprise Annual", etc.
/// Lié aux abonnements clients et créé côté Stripe.
/// </summary>
public class Plan
{
    /// <summary>Identifiant unique MongoDB</summary>
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string Id { get; set; } = string.Empty;

    /// <summary>Code machine du plan (ex: "plan_pro_monthly") pour identification</summary>
    public string Code { get; set; } = string.Empty;
    
    /// <summary>Nom lisible du plan (ex: "Plan Pro - Mensuel")</summary>
    public string Name { get; set; } = string.Empty;
    
    /// <summary>Montant récurrent en centimes (ex: 9900 pour 99,00 EUR/mois)</summary>
    public long AmountMinor { get; set; }
    
    /// <summary>Code devise ISO</summary>
    public string Currency { get; set; } = "EUR";
    
    /// <summary>Période de facturation: Month, Year, etc.</summary>
    public BillingInterval Interval { get; set; } = BillingInterval.Month;
    
    /// <summary>Si False, le plan n'apparaît plus dans les offres</summary>
    public bool Active { get; set; } = true;
    
    /// <summary>Métadonnées additionnelles (capacités, limites spécifiques au plan, etc.)</summary>
    public Dictionary<string, string> Metadata { get; set; } = new();
    
    /// <summary>Timestamp UTC de création</summary>
    public DateTime CreatedAtUtc { get; set; } = DateTime.UtcNow;
    
    /// <summary>Timestamp UTC de dernière mise à jour</summary>
    public DateTime UpdatedAtUtc { get; set; } = DateTime.UtcNow;
}
