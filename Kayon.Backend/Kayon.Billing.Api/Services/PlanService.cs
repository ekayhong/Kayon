using Kayon.Billing.Api.DTOs;
using Kayon.Billing.Api.Models;
using MongoDB.Driver;

namespace Kayon.Billing.Api.Services;

public class PlanService
{
    private readonly IMongoCollection<Plan> _collection;

    public PlanService(IMongoDatabase database)
    {
        _collection = database.GetCollection<Plan>("billing_plans");
    }

    public Task<List<Plan>> GetAllAsync()
        => _collection.Find(_ => true).ToListAsync();

    public async Task<Plan?> GetByIdAsync(string id)
        => await _collection.Find(plan => plan.Id == id).FirstOrDefaultAsync();

    public async Task<Plan> CreateAsync(CreatePlanRequest request)
    {
        var plan = new Plan
        {
            Code = request.Code.Trim(),
            Name = request.Name.Trim(),
            AmountMinor = request.AmountMinor,
            Currency = request.Currency.Trim().ToUpperInvariant(),
            Interval = request.Interval,
            Active = true,
            CreatedAtUtc = DateTime.UtcNow,
            UpdatedAtUtc = DateTime.UtcNow
        };

        await _collection.InsertOneAsync(plan);
        return plan;
    }

    public Task<Plan?> UpdateStatusAsync(string id, bool active)
    {
        var update = Builders<Plan>.Update
            .Set(plan => plan.Active, active)
            .Set(plan => plan.UpdatedAtUtc, DateTime.UtcNow);

        return _collection.FindOneAndUpdateAsync<Plan, Plan?>(
            plan => plan.Id == id,
            update,
            new FindOneAndUpdateOptions<Plan, Plan?> { ReturnDocument = ReturnDocument.After });
    }
}
