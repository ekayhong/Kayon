using Kayon.Api.Configurations;
using Kayon.Api.Models;
using MongoDB.Bson;
using MongoDB.Driver;

namespace Kayon.Api.Services;

public class UserTablePreferenceService : IUserTablePreferenceService
{
    private readonly IMongoCollection<UserTablePreference> _collection;

    public UserTablePreferenceService(IMongoDatabase database)
    {
        _collection = database.GetCollection<UserTablePreference>(
            MongoDbSettings.Collections.UserTablePreferences);
    }

    public async Task<UserTablePreference?> GetAsync(string userId, string scope, string? agencyId)
    {
        var filter = BuildFilter(userId, scope, agencyId);
        return await _collection.Find(filter).FirstOrDefaultAsync();
    }

    public async Task<UserTablePreference> UpsertAsync(
        string userId,
        string scope,
        string? agencyId,
        BsonDocument payload,
        DateTime? clientUpdatedAtUtc = null)
    {
        var filter = BuildFilter(userId, scope, agencyId);
        var normalizedAgencyId = NormalizeAgencyId(agencyId);

        if (clientUpdatedAtUtc.HasValue)
        {
            var current = await _collection.Find(filter).FirstOrDefaultAsync();
            if (current != null && current.UpdatedAtUtc > clientUpdatedAtUtc.Value)
            {
                throw new UserTablePreferenceConcurrencyException(current);
            }
        }

        var update = Builders<UserTablePreference>.Update
            .Set(x => x.UserId, userId)
            .Set(x => x.Scope, NormalizeScope(scope))
            .Set(x => x.AgencyId, normalizedAgencyId)
            .Set(x => x.Payload, payload)
            .Set(x => x.UpdatedAtUtc, DateTime.UtcNow);

        var options = new FindOneAndUpdateOptions<UserTablePreference>
        {
            IsUpsert = true,
            ReturnDocument = ReturnDocument.After
        };

        return await _collection.FindOneAndUpdateAsync(filter, update, options);
    }

    public async Task<bool> DeleteAsync(string userId, string scope, string? agencyId)
    {
        var filter = BuildFilter(userId, scope, agencyId);
        var result = await _collection.DeleteOneAsync(filter);
        return result.DeletedCount > 0;
    }

    private static FilterDefinition<UserTablePreference> BuildFilter(string userId, string scope, string? agencyId)
    {
        var normalizedScope = NormalizeScope(scope);
        var normalizedAgency = NormalizeAgencyId(agencyId);

        return Builders<UserTablePreference>.Filter.And(
            Builders<UserTablePreference>.Filter.Eq(x => x.UserId, userId),
            Builders<UserTablePreference>.Filter.Eq(x => x.Scope, normalizedScope),
            normalizedAgency == null
                ? Builders<UserTablePreference>.Filter.Eq(x => x.AgencyId, (string?)null)
                : Builders<UserTablePreference>.Filter.Eq(x => x.AgencyId, normalizedAgency)
        );
    }

    private static string NormalizeScope(string scope) => scope.Trim().ToLowerInvariant();

    private static string? NormalizeAgencyId(string? agencyId)
    {
        if (string.IsNullOrWhiteSpace(agencyId))
        {
            return null;
        }

        return agencyId.Trim();
    }
}
