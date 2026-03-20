using Kayon.Api.Models;
using MongoDB.Driver;

namespace Kayon.Api.Services;

public class BillingEventHistoryService
{
    private readonly IMongoCollection<BillingEvent> _collection;
    private readonly ILogger<BillingEventHistoryService> _logger;

    public BillingEventHistoryService(
        IMongoDatabase database,
        ILogger<BillingEventHistoryService> logger)
    {
        _collection = database.GetCollection<BillingEvent>("billing_events");
        _logger = logger;
    }

    public async Task<BillingEvent?> GetByDonationAndTypeAsync(string donationId, string eventType)
    {
        var filter = Builders<BillingEvent>.Filter.And(
            Builders<BillingEvent>.Filter.Eq(e => e.DonationId, donationId),
            Builders<BillingEvent>.Filter.Eq(e => e.EventType, eventType));

        return await _collection.Find(filter).FirstOrDefaultAsync();
    }

    public async Task<bool> MarkAsConsumedAsync(string donationId, string eventType)
    {
        var filter = Builders<BillingEvent>.Filter.And(
            Builders<BillingEvent>.Filter.Eq(e => e.DonationId, donationId),
            Builders<BillingEvent>.Filter.Eq(e => e.EventType, eventType),
            Builders<BillingEvent>.Filter.Ne(e => e.Status, "consumed"));

        var update = Builders<BillingEvent>.Update
            .Set(e => e.Status, "consumed")
            .Set(e => e.ConsumedAtUtc, DateTime.UtcNow);

        var result = await _collection.UpdateOneAsync(filter, update);
        return result.ModifiedCount > 0;
    }

    public async Task<List<BillingEvent>> GetUnconsumedAsync(int limit = 100)
    {
        // Récupère uniquement les events "published" (pas "consumed" ni "failed")
        // "failed" sont exclus volontairement : ils nécessitent une intervention manuelle
        var filter = Builders<BillingEvent>.Filter.Eq(e => e.Status, "published");
        return await _collection
            .Find(filter)
            .SortBy(e => e.PublishedAtUtc) // FIFO : les plus anciens en premier
            .Limit(limit)
            .ToListAsync();
    }

    /// <summary>
    /// Marque un event comme échoué avec le message d'erreur.
    /// Joue le rôle de dead letter queue — visible dans les logs / backoffice.
    /// </summary>
    public async Task MarkAsFailedAsync(string eventId, string errorMessage)
    {
        var filter = Builders<BillingEvent>.Filter.Eq(e => e.Id, eventId);
        var update = Builders<BillingEvent>.Update
            .Set(e => e.Status, "failed")
            .Set(e => e.ErrorMessage, errorMessage);

        await _collection.UpdateOneAsync(filter, update);
    }
}
