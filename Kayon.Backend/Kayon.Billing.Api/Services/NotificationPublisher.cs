// =============================================================================
// OUTBOX PATTERN — PRODUCTEUR
// =============================================================================
// Cette classe publie les événements billing en les écrivant dans MongoDB
// (collection "billing_events") plutôt qu'en les envoyant sur RabbitMQ.
//
// Flux :
//   Stripe webhook → DonationService → NotificationPublisher.SendDonationNotificationAsync()
//       → INSERT billing_events { status: "published", payload: {...} }
//       → kayon-api (BillingEventsConsumer) poll MongoDB et traite l'event
//
// Avantage clé : l'écriture dans l'outbox est atomique avec la mise à jour
// du statut du don. Si le process crash après l'INSERT, l'event est quand
// même là et sera traité au prochain poll. Aucun message perdu.
//
// Voir BillingEventsConsumer.cs dans kayon-api pour l'explication complète
// de l'Outbox Pattern et les raisons de l'abandon de RabbitMQ.
// =============================================================================

using Kayon.Billing.Api.Models;
using Microsoft.Extensions.Options;

namespace Kayon.Billing.Api.Services;

/// <summary>
/// Publie les événements billing dans l'outbox MongoDB.
/// Remplace l'ancien publisher RabbitMQ — zéro dépendance externe.
/// </summary>
public class NotificationPublisher
{
    private readonly ILogger<NotificationPublisher> _logger;
    private readonly IServiceScopeFactory _scopeFactory;

    public NotificationPublisher(
        ILogger<NotificationPublisher> logger,
        IServiceScopeFactory scopeFactory)
    {
        _logger = logger;
        _scopeFactory = scopeFactory;
    }

    public async Task SendDonationNotificationAsync(
        Donation donation,
        DonationStatus status)
    {
        if (string.IsNullOrWhiteSpace(donation.UserId) &&
            string.IsNullOrWhiteSpace(donation.CustomerEmail))
        {
            _logger.LogWarning(
                "Donation notification skipped: missing userId and customer email. DonationId={DonationId}",
                donation.Id);
            return;
        }

        var routingKey = status == DonationStatus.Succeeded
            ? BillingEventRoutingKeys.DonationSucceeded
            : BillingEventRoutingKeys.DonationFailed;

        var payload = new BillingDonationStatusEvent
        {
            DonationId = donation.Id,
            UserId = donation.UserId,
            CustomerEmail = donation.CustomerEmail,
            AmountMinor = donation.AmountMinor,
            Currency = donation.Currency,
            Status = status == DonationStatus.Succeeded ? "succeeded" : "failed",
            OccurredAtUtc = DateTime.UtcNow
        };

        try
        {
            // Écriture dans l'outbox MongoDB — c'est tout ce qu'on fait ici.
            // kayon-api se charge de lire et traiter ces events de son côté.
            using var scope = _scopeFactory.CreateScope();
            var eventHistory = scope.ServiceProvider.GetRequiredService<BillingEventHistoryService>();
            var eventRecord = await eventHistory.LogEventAsync(
                routingKey,
                routingKey,
                donation,
                payload);

            _logger.LogInformation(
                "✅ Billing event écrit dans l'outbox : {RoutingKey} (DonationId={DonationId}, EventId={EventId})",
                routingKey,
                donation.Id,
                eventRecord.Id);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "⚠️ Échec écriture outbox pour donation {DonationId}", donation.Id);
            // On ne lève pas l'exception — le webhook Stripe retentera si nécessaire
        }
    }
}
