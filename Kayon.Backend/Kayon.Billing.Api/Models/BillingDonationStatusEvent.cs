namespace Kayon.Billing.Api.Models;

/// <summary>
/// Événement publié sur RabbitMQ lors d'un changement de statut de don (succès/échec).
/// Format JSON échangé entre Kayon.Billing.Api (producteur) et Kayon.Api (consommateur).
/// Routing keys: "billing.donation.succeeded" ou "billing.donation.failed"
/// </summary>
public class BillingDonationStatusEvent
{
    /// <summary>ID du don associé</summary>
    public string DonationId { get; set; } = string.Empty;
    
    /// <summary>ID utilisateur du donateur (peut être null pour les dons anonymes)</summary>
    public string? UserId { get; set; }
    
    /// <summary>Email du client/donateur</summary>
    public string? CustomerEmail { get; set; }
    
    /// <summary>Montant du don en centimes (ex: 2500 pour 25,00 EUR)</summary>
    public long AmountMinor { get; set; }
    
    /// <summary>Code devise ISO (EUR, USD, etc.)</summary>
    public string Currency { get; set; } = "eur";
    
    /// <summary>Statut final: "succeeded" (succès) ou "failed" (échoué)</summary>
    public string Status { get; set; } = "succeeded";
    
    /// <summary>Timestamp UTC du changement d'état</summary>
    public DateTime OccurredAtUtc { get; set; } = DateTime.UtcNow;
}
