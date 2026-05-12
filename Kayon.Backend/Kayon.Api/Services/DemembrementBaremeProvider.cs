using Kayon.Api.Configurations;
using Kayon.Api.Models;
using Microsoft.Extensions.Caching.Memory;
using Microsoft.Extensions.Options;
using MongoDB.Driver;

namespace Kayon.Api.Services;

public interface IDemembrementBaremeProvider
{
    Task<DemembrementBaremeSettings> GetActiveBaremeAsync(string? agencyId, CancellationToken cancellationToken = default);
}

public class DemembrementBaremeProvider : IDemembrementBaremeProvider
{
    private const string CacheKeyPrefix = "demembrement_bareme_active:";

    private readonly IMongoCollection<DemembrementBaremeDocument> _collection;
    private readonly IMemoryCache _cache;
    private readonly IOptionsMonitor<DemembrementBaremeSettings> _fallbackOptions;

    public DemembrementBaremeProvider(
        IMongoDatabase database,
        IMemoryCache cache,
        IOptionsMonitor<DemembrementBaremeSettings> fallbackOptions)
    {
        _collection = database.GetCollection<DemembrementBaremeDocument>("demembrement_baremes");
        _cache = cache;
        _fallbackOptions = fallbackOptions;
    }

    public async Task<DemembrementBaremeSettings> GetActiveBaremeAsync(string? agencyId, CancellationToken cancellationToken = default)
    {
        var normalizedAgencyId = string.IsNullOrWhiteSpace(agencyId) ? null : agencyId.Trim();
        var cacheKey = $"{CacheKeyPrefix}{normalizedAgencyId ?? "global"}";

        if (_cache.TryGetValue<DemembrementBaremeSettings>(cacheKey, out var cached) && cached is not null)
        {
            return cached;
        }

        var now = DateTime.UtcNow;

        DemembrementBaremeDocument? document = null;

        if (!string.IsNullOrWhiteSpace(normalizedAgencyId))
        {
            var agencyFilter = Builders<DemembrementBaremeDocument>.Filter.And(
                Builders<DemembrementBaremeDocument>.Filter.Eq(x => x.IsActive, true),
                Builders<DemembrementBaremeDocument>.Filter.Eq(x => x.AgencyId, normalizedAgencyId),
                Builders<DemembrementBaremeDocument>.Filter.Lte(x => x.EffectiveFrom, now));

            document = await _collection
                .Find(agencyFilter)
                .SortByDescending(x => x.EffectiveFrom)
                .ThenByDescending(x => x.UpdatedAt)
                .FirstOrDefaultAsync(cancellationToken);
        }

        if (document is null)
        {
            var globalFilter = Builders<DemembrementBaremeDocument>.Filter.And(
                Builders<DemembrementBaremeDocument>.Filter.Eq(x => x.IsActive, true),
                Builders<DemembrementBaremeDocument>.Filter.Eq(x => x.AgencyId, null),
                Builders<DemembrementBaremeDocument>.Filter.Lte(x => x.EffectiveFrom, now));

            document = await _collection
                .Find(globalFilter)
                .SortByDescending(x => x.EffectiveFrom)
                .ThenByDescending(x => x.UpdatedAt)
                .FirstOrDefaultAsync(cancellationToken);
        }

        var resolved = document is null
            ? Clone(_fallbackOptions.CurrentValue)
            : new DemembrementBaremeSettings
            {
                DefaultUsufructPercentage = document.DefaultUsufructPercentage,
                LifeUsufructByAge = document.LifeUsufructByAge,
                FixedTermUsufructByYears = document.FixedTermUsufructByYears,
            };

        _cache.Set(
            cacheKey,
            resolved,
            new MemoryCacheEntryOptions
            {
                AbsoluteExpirationRelativeToNow = TimeSpan.FromMinutes(5)
            });

        return resolved;
    }

    private static DemembrementBaremeSettings Clone(DemembrementBaremeSettings source)
    {
        return new DemembrementBaremeSettings
        {
            DefaultUsufructPercentage = source.DefaultUsufructPercentage,
            LifeUsufructByAge = source.LifeUsufructByAge
                .Select(x => new AgeBracket { MaxAge = x.MaxAge, UsufructPercentage = x.UsufructPercentage })
                .ToList(),
            FixedTermUsufructByYears = source.FixedTermUsufructByYears
                .Select(x => new FixedTermBracket { MaxYears = x.MaxYears, UsufructPercentage = x.UsufructPercentage })
                .ToList(),
        };
    }
}
