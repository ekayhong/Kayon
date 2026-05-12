using Kayon.Billing.Api.DTOs;
using Kayon.Billing.Api.Models;
using MongoDB.Driver;

namespace Kayon.Billing.Api.Services;

public class EntitlementService
{
    private readonly IMongoCollection<Entitlement> _collection;

    public EntitlementService(IMongoDatabase database)
    {
        _collection = database.GetCollection<Entitlement>("billing_entitlements");
    }

    public Task<List<Entitlement>> GetByCustomerIdAsync(string customerId)
        => _collection.Find(entitlement => entitlement.CustomerId == customerId).ToListAsync();

    public async Task<Entitlement?> GetByIdAsync(string id)
        => await _collection.Find(entitlement => entitlement.Id == id).FirstOrDefaultAsync();

    public async Task<Entitlement> CreateAsync(CreateEntitlementRequest request)
    {
        var entitlement = new Entitlement
        {
            CustomerId = request.CustomerId,
            Feature = request.Feature.Trim(),
            Limit = request.Limit,
            Enabled = request.Enabled,
            UpdatedAtUtc = DateTime.UtcNow
        };

        await _collection.InsertOneAsync(entitlement);
        return entitlement;
    }

    public Task<Entitlement?> UpdateAsync(string id, UpdateEntitlementRequest request)
    {
        var update = Builders<Entitlement>.Update
            .Set(entitlement => entitlement.UpdatedAtUtc, DateTime.UtcNow);

        if (request.Limit.HasValue)
        {
            update = update.Set(entitlement => entitlement.Limit, request.Limit.Value);
        }

        if (request.Enabled.HasValue)
        {
            update = update.Set(entitlement => entitlement.Enabled, request.Enabled.Value);
        }

        return _collection.FindOneAndUpdateAsync<Entitlement, Entitlement?>(
            entitlement => entitlement.Id == id,
            update,
            new FindOneAndUpdateOptions<Entitlement, Entitlement?> { ReturnDocument = ReturnDocument.After });
    }
}
