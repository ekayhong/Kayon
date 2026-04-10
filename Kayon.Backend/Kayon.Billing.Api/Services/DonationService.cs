using Kayon.Billing.Api.Models;
using MongoDB.Driver;

namespace Kayon.Billing.Api.Services;

public class DonationService
{
    private readonly IMongoCollection<Donation> _collection;

    public DonationService(IMongoDatabase database)
    {
        _collection = database.GetCollection<Donation>("billing_donations");
    }

    public async Task<Donation> CreateAsync(Donation donation)
    {
        donation.CreatedAtUtc = DateTime.UtcNow;
        donation.UpdatedAtUtc = DateTime.UtcNow;
        await _collection.InsertOneAsync(donation);
        return donation;
    }

    public Task<Donation?> UpdateStatusBySessionIdAsync(
        string sessionId,
        DonationStatus status,
        string? paymentIntentId,
        string? subscriptionId)
    {
        var update = Builders<Donation>.Update
            .Set(donation => donation.Status, status)
            .Set(donation => donation.ProviderPaymentIntentId, paymentIntentId)
            .Set(donation => donation.ProviderSubscriptionId, subscriptionId)
            .Set(donation => donation.UpdatedAtUtc, DateTime.UtcNow);

        return _collection.FindOneAndUpdateAsync<Donation, Donation?>(
            donation => donation.ProviderSessionId == sessionId,
            update,
            new FindOneAndUpdateOptions<Donation, Donation?> { ReturnDocument = ReturnDocument.After });
    }

    public Task<Donation?> UpdateSessionIdAsync(string donationId, string sessionId)
    {
        var update = Builders<Donation>.Update
            .Set(donation => donation.ProviderSessionId, sessionId)
            .Set(donation => donation.UpdatedAtUtc, DateTime.UtcNow);

        return _collection.FindOneAndUpdateAsync<Donation, Donation?>(
            donation => donation.Id == donationId,
            update,
            new FindOneAndUpdateOptions<Donation, Donation?> { ReturnDocument = ReturnDocument.After });
    }

    public Task<Donation?> UpdateSubscriptionAsync(
        string donationId,
        string subscriptionId,
        string? paymentIntentId)
    {
        var update = Builders<Donation>.Update
            .Set(donation => donation.ProviderSubscriptionId, subscriptionId)
            .Set(donation => donation.ProviderPaymentIntentId, paymentIntentId)
            .Set(donation => donation.UpdatedAtUtc, DateTime.UtcNow);

        return _collection.FindOneAndUpdateAsync<Donation, Donation?>(
            donation => donation.Id == donationId,
            update,
            new FindOneAndUpdateOptions<Donation, Donation?> { ReturnDocument = ReturnDocument.After });
    }

    public Task<Donation?> UpdatePaymentIntentIdAsync(string donationId, string paymentIntentId)
    {
        var update = Builders<Donation>.Update
            .Set(donation => donation.ProviderPaymentIntentId, paymentIntentId)
            .Set(donation => donation.UpdatedAtUtc, DateTime.UtcNow);

        return _collection.FindOneAndUpdateAsync<Donation, Donation?>(
            donation => donation.Id == donationId,
            update,
            new FindOneAndUpdateOptions<Donation, Donation?> { ReturnDocument = ReturnDocument.After });
    }

    public Task<Donation?> UpdateStatusByPaymentIntentIdAsync(
        string paymentIntentId,
        DonationStatus status)
    {
        var update = Builders<Donation>.Update
            .Set(donation => donation.Status, status)
            .Set(donation => donation.UpdatedAtUtc, DateTime.UtcNow);

        return _collection.FindOneAndUpdateAsync<Donation, Donation?>(
            donation => donation.ProviderPaymentIntentId == paymentIntentId,
            update,
            new FindOneAndUpdateOptions<Donation, Donation?> { ReturnDocument = ReturnDocument.After });
    }

    public Task<Donation?> UpdateStatusBySubscriptionIdAsync(
        string subscriptionId,
        DonationStatus status)
    {
        var update = Builders<Donation>.Update
            .Set(donation => donation.Status, status)
            .Set(donation => donation.UpdatedAtUtc, DateTime.UtcNow);

        return _collection.FindOneAndUpdateAsync<Donation, Donation?>(
            donation => donation.ProviderSubscriptionId == subscriptionId,
            update,
            new FindOneAndUpdateOptions<Donation, Donation?> { ReturnDocument = ReturnDocument.After });
    }

    public async Task<List<Donation>> GetAllAsync()
    {
        return await _collection.Find(FilterDefinition<Donation>.Empty)
            .SortByDescending(d => d.CreatedAtUtc)
            .ToListAsync();
    }

    public async Task<Donation?> GetByIdAsync(string id)
    {
        return await _collection.Find(d => d.Id == id).FirstOrDefaultAsync();
    }
}
