using Kayon.Billing.Api.Models;
using MongoDB.Bson;
using MongoDB.Driver;

namespace Kayon.Billing.Api.Services;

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

    public async Task<BillingEvent> LogEventAsync(
        string eventType,
        string routingKey,
        Donation donation,
        BillingDonationStatusEvent payload)
    {
        var @event = new BillingEvent
        {
            EventType = eventType,
            RoutingKey = routingKey,
            DonationId = donation.Id,
            UserId = donation.UserId,
            CustomerEmail = donation.CustomerEmail,
            AmountMinor = donation.AmountMinor,
            Currency = donation.Currency,
            Payload = BsonDocument.Parse(System.Text.Json.JsonSerializer.Serialize(payload)),
            PublishedAtUtc = DateTime.UtcNow,
            Status = "published"
        };

        try
        {
            await _collection.InsertOneAsync(@event);
            _logger.LogInformation(
                "✅ Event logged: {EventType} (id: {EventId}, donation: {DonationId})",
                eventType,
                @event.Id,
                donation.Id);
            return @event;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to log event to history");
            throw;
        }
    }

    public async Task<bool> MarkAsConsumedAsync(string donationId, string eventType)
    {
        var filter = Builders<BillingEvent>.Filter.And(
            Builders<BillingEvent>.Filter.Eq(e => e.DonationId, donationId),
            Builders<BillingEvent>.Filter.Eq(e => e.EventType, eventType));

        var update = Builders<BillingEvent>.Update
            .Set(e => e.Status, "consumed")
            .Set(e => e.ConsumedAtUtc, DateTime.UtcNow);

        var result = await _collection.UpdateOneAsync(filter, update);
        return result.ModifiedCount > 0;
    }

    public async Task<BillingEvent?> GetByDonationAndTypeAsync(string donationId, string eventType)
    {
        var filter = Builders<BillingEvent>.Filter.And(
            Builders<BillingEvent>.Filter.Eq(e => e.DonationId, donationId),
            Builders<BillingEvent>.Filter.Eq(e => e.EventType, eventType));

        return await _collection.Find(filter).FirstOrDefaultAsync();
    }

    public async Task<List<BillingEvent>> GetUnconsumedAsync(int limit = 100)
    {
        var filter = Builders<BillingEvent>.Filter.Eq(e => e.Status, "published");
        return await _collection
            .Find(filter)
            .SortBy(e => e.PublishedAtUtc)
            .Limit(limit)
            .ToListAsync();
    }

    public async Task MarkAsFailedAsync(string eventId, string errorMessage)
    {
        var filter = Builders<BillingEvent>.Filter.Eq(e => e.Id, eventId);
        var update = Builders<BillingEvent>.Update
            .Set(e => e.Status, "failed")
            .Set(e => e.ErrorMessage, errorMessage);

        await _collection.UpdateOneAsync(filter, update);
    }
}
