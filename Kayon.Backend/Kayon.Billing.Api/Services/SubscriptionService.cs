using Kayon.Billing.Api.DTOs;
using Kayon.Billing.Api.Models;
using MongoDB.Driver;

namespace Kayon.Billing.Api.Services;

public class SubscriptionService
{
    private readonly IMongoCollection<Subscription> _collection;

    public SubscriptionService(IMongoDatabase database)
    {
        _collection = database.GetCollection<Subscription>("billing_subscriptions");
    }

    public async Task<Subscription?> GetByIdAsync(string id)
        => await _collection.Find(subscription => subscription.Id == id).FirstOrDefaultAsync();

    public Task<List<Subscription>> GetByCustomerIdAsync(string customerId)
        => _collection.Find(subscription => subscription.CustomerId == customerId).ToListAsync();

    public async Task<Subscription> CreateAsync(CreateSubscriptionRequest request)
    {
        var now = DateTime.UtcNow;
        var subscription = new Subscription
        {
            CustomerId = request.CustomerId,
            PlanId = request.PlanId,
            Quantity = request.Quantity,
            Status = SubscriptionStatus.Active,
            CurrentPeriodStartUtc = now,
            CurrentPeriodEndUtc = now.AddMonths(1),
            CreatedAtUtc = now,
            UpdatedAtUtc = now
        };

        await _collection.InsertOneAsync(subscription);
        return subscription;
    }

    public Task<Subscription?> UpdateAsync(string id, UpdateSubscriptionRequest request)
    {
        var update = Builders<Subscription>.Update
            .Set(subscription => subscription.UpdatedAtUtc, DateTime.UtcNow);

        if (!string.IsNullOrWhiteSpace(request.PlanId))
        {
            update = update.Set(subscription => subscription.PlanId, request.PlanId!);
        }

        if (request.Quantity.HasValue)
        {
            update = update.Set(subscription => subscription.Quantity, request.Quantity.Value);
        }

        return _collection.FindOneAndUpdateAsync<Subscription, Subscription?>(
            subscription => subscription.Id == id,
            update,
            new FindOneAndUpdateOptions<Subscription, Subscription?> { ReturnDocument = ReturnDocument.After });
    }

    public Task<Subscription?> UpdateStatusAsync(string id, SubscriptionStatus status)
    {
        var update = Builders<Subscription>.Update
            .Set(subscription => subscription.Status, status)
            .Set(subscription => subscription.UpdatedAtUtc, DateTime.UtcNow);

        return _collection.FindOneAndUpdateAsync<Subscription, Subscription?>(
            subscription => subscription.Id == id,
            update,
            new FindOneAndUpdateOptions<Subscription, Subscription?> { ReturnDocument = ReturnDocument.After });
    }

    public Task<Subscription?> UpdateStatusByProviderIdAsync(string providerId, SubscriptionStatus status)
    {
        var update = Builders<Subscription>.Update
            .Set(subscription => subscription.Status, status)
            .Set(subscription => subscription.UpdatedAtUtc, DateTime.UtcNow);

        return _collection.FindOneAndUpdateAsync<Subscription, Subscription?>(
            subscription => subscription.ProviderSubscriptionId == providerId,
            update,
            new FindOneAndUpdateOptions<Subscription, Subscription?> { ReturnDocument = ReturnDocument.After });
    }
}
