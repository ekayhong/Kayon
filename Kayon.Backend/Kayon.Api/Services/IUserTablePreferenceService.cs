using Kayon.Api.Models;
using MongoDB.Bson;

namespace Kayon.Api.Services;

public interface IUserTablePreferenceService
{
    Task<UserTablePreference?> GetAsync(string userId, string scope, string? agencyId);
    Task<UserTablePreference> UpsertAsync(
        string userId,
        string scope,
        string? agencyId,
        BsonDocument payload,
        DateTime? clientUpdatedAtUtc = null);
    Task<bool> DeleteAsync(string userId, string scope, string? agencyId);
}
