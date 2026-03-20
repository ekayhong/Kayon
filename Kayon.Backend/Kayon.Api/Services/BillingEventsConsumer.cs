// =============================================================================
// POURQUOI ON ABANDONNE RABBITMQ (pour le moment)
// =============================================================================
// RabbitMQ est un excellent message broker, mais il représente un coût
// infrastructure non négligeable en phase de démarrage :
//
//   - Azure Service Bus Standard (le remplaçant naturel de RabbitMQ sur Azure)
//     coûte ~10 $/mois de frais fixes par subscription, même à trafic zéro.
//   - Héberger RabbitMQ soi-même (Docker/K8s) ajoute de la complexité opérationnelle
//     et consomme des ressources Container Apps (vCPU/mémoire) qui entament
//     le quota gratuit mensuel (180 000 vCPU-s).
//   - CloudAMQP free tier (Little Lemur) est trop limité pour la prod.
//   - Event Hubs Basic et Event Grid ne supportent pas les patterns
//     exchange/topic/routing-key/dead-letter utilisés dans le code.
//
// DÉCISION : remplacer RabbitMQ par l'Outbox Pattern sur MongoDB.
// Coût : 0 $ (MongoDB est déjà là). Réécriture : ~2h. Fiabilité : équivalente.
// Quand revenir à un vrai broker : dès que le trafic justifie le coût,
// ou si on a besoin de fan-out vers plusieurs consommateurs simultanés.
//
// =============================================================================
// L'OUTBOX PATTERN — EXPLICATION DÉTAILLÉE
// =============================================================================
//
// Problème original avec RabbitMQ :
//   kayon-billing écrit en base ET publie sur RabbitMQ dans la même opération.
//   Si RabbitMQ est down au moment de la publication, le message est perdu.
//   C'est le problème classique des "two-phase commits" distribués.
//
// Solution — Outbox Pattern :
//
//   PRODUCTEUR (kayon-billing) :
//   ┌─────────────────────────────────────────────────────────┐
//   │  1. Stripe webhook reçu (donation succeeded/failed)     │
//   │  2. Mise à jour du statut Donation dans MongoDB         │
//   │  3. Insertion d'un BillingEvent dans la collection      │
//   │     "billing_events" avec Status = "published"          │
//   │     ← C'est l'OUTBOX : une table/collection de messages │
//   │       en attente, persistée atomiquement avec la donnée │
//   └─────────────────────────────────────────────────────────┘
//
//   CONSOMMATEUR (kayon-api) — ce fichier :
//   ┌─────────────────────────────────────────────────────────┐
//   │  BackgroundService qui tourne en boucle toutes les Xs   │
//   │  1. SELECT * FROM billing_events WHERE status="published"│
//   │  2. Pour chaque event :                                  │
//   │     a. Traiter le message (créer notification user)      │
//   │     b. UPDATE billing_events SET status="consumed"       │
//   │     c. Si erreur → status="failed" + ErrorMessage        │
//   │  3. Attendre PollIntervalSeconds, recommencer            │
//   └─────────────────────────────────────────────────────────┘
//
// Garanties :
//   ✅ At-least-once delivery : si le consommateur crash après traitement
//      mais avant le UPDATE, il retraitera au prochain poll.
//      → L'idempotence est assurée par le check Status != "consumed"
//        dans MarkAsConsumedAsync (UpdateOne retourne ModifiedCount=0
//        si déjà consommé, on ignore silencieusement).
//
//   ✅ Durabilité : les events sont dans MongoDB (répliqué, durable).
//      Même si kayon-api est down 2h, les events l'attendent.
//
//   ✅ Dead letter : Status = "failed" + ErrorMessage joue le rôle
//      de dead letter queue. Consultable via /health ou backoffice.
//
//   ✅ Pas de dépendance externe : MongoDB est déjà requis par l'app.
//
// Compromis accepté :
//   ⚠️  Latence : au lieu d'une notification quasi-instantanée (ms),
//      l'utilisateur la reçoit dans les PollIntervalSeconds (10s par défaut).
//      Pour des notifications de don, c'est totalement acceptable.
//
//   ⚠️  Polling MongoDB : ~8 640 requêtes/jour (toutes les 10s).
//      Sur Cosmos DB M0 gratuit, c'est négligeable.
//
// =============================================================================

using MongoDB.Bson;
using System.Text.Json;
using Kayon.Api.Models;
using Microsoft.Extensions.Hosting;

namespace Kayon.Api.Services;

/// <summary>
/// Consommateur Outbox Pattern : poll MongoDB toutes les X secondes
/// pour traiter les BillingEvents publiés par kayon-billing.
/// Remplace l'ancien BillingEventsConsumer basé sur RabbitMQ.
/// </summary>
public class BillingEventsConsumer : BackgroundService
{
    private readonly ILogger<BillingEventsConsumer> _logger;
    private readonly IServiceProvider _serviceProvider;

    // Intervalle de polling en secondes.
    // 60s = ~1 440 requêtes/jour sur MongoDB — suffisant pour des notifications de don.
    // Réduire à 30s si la latence devient un problème métier.
    private const int PollIntervalSeconds = 60;

    // Nombre max d'events traités par cycle pour éviter de bloquer trop longtemps.
    private const int BatchSize = 20;

    public BillingEventsConsumer(
        ILogger<BillingEventsConsumer> logger,
        IServiceProvider serviceProvider)
    {
        _logger = logger;
        _serviceProvider = serviceProvider;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        _logger.LogInformation("🚀 BillingEventsConsumer (Outbox/MongoDB) démarré — poll toutes les {Interval}s", PollIntervalSeconds);

        while (!stoppingToken.IsCancellationRequested)
        {
            try
            {
                await ProcessPendingEventsAsync(stoppingToken);
            }
            catch (Exception ex) when (ex is not OperationCanceledException)
            {
                // On log mais on ne crash pas — le BackgroundService reprend au prochain cycle
                _logger.LogError(ex, "Erreur inattendue dans le cycle de polling BillingEventsConsumer");
            }

            await Task.Delay(TimeSpan.FromSeconds(PollIntervalSeconds), stoppingToken);
        }

        _logger.LogInformation("🛑 BillingEventsConsumer arrêté");
    }

    private async Task ProcessPendingEventsAsync(CancellationToken cancellationToken)
    {
        using var scope = _serviceProvider.CreateScope();
        var eventHistoryService = scope.ServiceProvider.GetRequiredService<BillingEventHistoryService>();

        // Étape 1 : récupérer les events en attente (status = "published")
        var pendingEvents = await eventHistoryService.GetUnconsumedAsync(BatchSize);

        if (pendingEvents.Count == 0)
            return;

        _logger.LogInformation("📬 {Count} billing event(s) en attente à traiter", pendingEvents.Count);

        foreach (var billingEvent in pendingEvents)
        {
            if (cancellationToken.IsCancellationRequested) break;
            await HandleEventAsync(billingEvent, scope, cancellationToken);
        }
    }

    private async Task HandleEventAsync(
        BillingEvent billingEvent,
        IServiceScope scope,
        CancellationToken cancellationToken)
    {
        var eventHistoryService = scope.ServiceProvider.GetRequiredService<BillingEventHistoryService>();

        try
        {
            // Désérialiser le payload depuis le BsonDocument stocké dans MongoDB
            var payloadJson = billingEvent.Payload.ToJson();
            var payload = JsonSerializer.Deserialize<BillingDonationStatusEvent>(payloadJson, new JsonSerializerOptions
            {
                PropertyNameCaseInsensitive = true
            });

            if (payload == null)
            {
                _logger.LogWarning("Payload null pour BillingEvent {EventId} — marqué consommé sans traitement", billingEvent.Id);
                await eventHistoryService.MarkAsConsumedAsync(billingEvent.DonationId, billingEvent.EventType);
                return;
            }

            // Résoudre le userId si absent (lookup par email)
            var targetUserId = billingEvent.UserId;
            if (string.IsNullOrWhiteSpace(targetUserId) && !string.IsNullOrWhiteSpace(billingEvent.CustomerEmail))
            {
                var userService = scope.ServiceProvider.GetRequiredService<IUserService>();
                var user = await userService.GetByEmailAsync(billingEvent.CustomerEmail);
                targetUserId = user?.Id;

                if (!string.IsNullOrWhiteSpace(targetUserId))
                    _logger.LogInformation(
                        "UserId résolu depuis email pour DonationId={DonationId}", billingEvent.DonationId);
            }

            if (string.IsNullOrWhiteSpace(targetUserId))
            {
                _logger.LogWarning(
                    "BillingEvent {EventId} : userId introuvable (DonationId={DonationId}, Email={Email}) — marqué consommé",
                    billingEvent.Id, billingEvent.DonationId, billingEvent.CustomerEmail);
                await eventHistoryService.MarkAsConsumedAsync(billingEvent.DonationId, billingEvent.EventType);
                return;
            }

            var amount = billingEvent.AmountMinor / 100.0m;
            var isSuccess = string.Equals(payload.Status, "succeeded", StringComparison.OrdinalIgnoreCase);

            // Étape 2 : créer la notification utilisateur
            var notification = new UserNotification
            {
                UserId = targetUserId,
                Type = isSuccess ? "success" : "error",
                Title = isSuccess ? "Don recu" : "Don echoue",
                Message = isSuccess
                    ? $"Merci pour votre don de {amount:F2} {billingEvent.Currency}."
                    : $"Votre don de {amount:F2} {billingEvent.Currency} a echoue.",
                ActionUrl = "/my-donation"
            };

            var notificationService = scope.ServiceProvider.GetRequiredService<INotificationService>();
            await notificationService.CreateAsync(notification);

            // Étape 3 : marquer l'event comme consommé dans l'outbox
            // → idempotent : si déjà consommé, UpdateOne retourne ModifiedCount=0, on ignore
            await eventHistoryService.MarkAsConsumedAsync(billingEvent.DonationId, billingEvent.EventType);

            _logger.LogInformation(
                "✅ BillingEvent traité : {EventType} (DonationId={DonationId}, UserId={UserId})",
                billingEvent.EventType, billingEvent.DonationId, targetUserId);
        }
        catch (Exception ex)
        {
            // Étape 3 (erreur) : marquer comme failed avec le message d'erreur
            // → sera visible dans le backoffice / logs pour investigation
            _logger.LogError(ex,
                "❌ Échec traitement BillingEvent {EventId} (DonationId={DonationId})",
                billingEvent.Id, billingEvent.DonationId);

            await eventHistoryService.MarkAsFailedAsync(billingEvent.Id, ex.Message);
        }
    }
}
