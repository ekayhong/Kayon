using Kayon.Api.Configurations;
using Kayon.Api.Models;
using MongoDB.Driver;

namespace Kayon.Api.Services;

public class DeviceTokenService : IDeviceTokenService
{
    private readonly IMongoCollection<DeviceToken> _tokens;

    public DeviceTokenService(IMongoDatabase database)
    {
        _tokens = database.GetCollection<DeviceToken>(
            MongoDbSettings.Collections.DeviceTokens);
    }

    public async Task<DeviceToken> RegisterAsync(string userId, string token, string platform)
    {
        var filter = Builders<DeviceToken>.Filter.And(
            Builders<DeviceToken>.Filter.Eq(t => t.UserId, userId),
            Builders<DeviceToken>.Filter.Eq(t => t.Token, token));

        var existing = await _tokens.Find(filter).FirstOrDefaultAsync();
        if (existing != null)
        {
            var update = Builders<DeviceToken>.Update
                .Set(t => t.Platform, platform)
                .Set(t => t.IsActive, true)
                .Set(t => t.UpdatedAtUtc, DateTime.UtcNow)
                .Set(t => t.LastSeenAtUtc, DateTime.UtcNow);

            await _tokens.UpdateOneAsync(filter, update);
            existing.Platform = platform;
            existing.IsActive = true;
            existing.UpdatedAtUtc = DateTime.UtcNow;
            existing.LastSeenAtUtc = DateTime.UtcNow;
            return existing;
        }

        var deviceToken = new DeviceToken
        {
            UserId = userId,
            Token = token,
            Platform = platform,
            IsActive = true,
            CreatedAtUtc = DateTime.UtcNow,
            UpdatedAtUtc = DateTime.UtcNow,
            LastSeenAtUtc = DateTime.UtcNow
        };

        await _tokens.InsertOneAsync(deviceToken);
        return deviceToken;
    }

    public async Task<bool> UnregisterAsync(string userId, string token)
    {
        var filter = Builders<DeviceToken>.Filter.And(
            Builders<DeviceToken>.Filter.Eq(t => t.UserId, userId),
            Builders<DeviceToken>.Filter.Eq(t => t.Token, token));

        var update = Builders<DeviceToken>.Update
            .Set(t => t.IsActive, false)
            .Set(t => t.UpdatedAtUtc, DateTime.UtcNow);

        var result = await _tokens.UpdateOneAsync(filter, update);
        return result.MatchedCount > 0;
    }

    public async Task<List<DeviceToken>> GetActiveTokensAsync(string userId)
    {
        return await _tokens
            .Find(t => t.UserId == userId && t.IsActive)
            .ToListAsync();
    }
}
