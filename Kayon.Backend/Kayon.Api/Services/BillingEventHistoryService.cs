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
        var filter = Builders<BillingEvent>.Filter.Ne(e => e.Status, "consumed");
        return await _collection
            .Find(filter)
            .SortByDescending(e => e.PublishedAtUtc)
            .Limit(limit)
            .ToListAsync();
    }
}
