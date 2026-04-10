namespace Kayon.Billing.Api.Models;

/// <summary>
/// Clés de routage RabbitMQ pour les événements de facturation.
/// Format: "billing.{entity}.{action}"
/// </summary>
public static class BillingEventRoutingKeys
{
    /// <summary>Événement: un don a été accepté avec succès</summary>
    public const string DonationSucceeded = "billing.donation.succeeded";
    
    /// <summary>Événement: un don a échoué</summary>
    public const string DonationFailed = "billing.donation.failed";
}
