using System.Collections.Concurrent;
using System.Diagnostics;
using System.Text.Json;
using System.Text.Json.Serialization;
using Kayon.Api.DTOs;
using Microsoft.Extensions.Caching.Memory;

namespace Kayon.Api.Services;

public interface IAddressProvider
{
    Task<IReadOnlyList<AddressSuggestionDto>> SearchAsync(
        string query,
        string? city,
        string? postalCode,
        int limit,
        CancellationToken cancellationToken = default);
}

public interface IAddressLookupService
{
    Task<IReadOnlyList<AddressSuggestionDto>> AutocompleteAsync(
        string query,
        string? city,
        string? postalCode,
        int limit,
        CancellationToken cancellationToken = default);
}

public interface IAddressLookupMetrics
{
    void RecordRequest();
    void RecordCacheHit();
    void RecordCacheMiss();
    void RecordProviderAttempt(string providerName, long elapsedMs, bool success);
    AddressLookupMetricsDto Snapshot();
}

public interface IAddressLookupRuntimeConfig
{
    bool FallbackEnabled { get; }
    void SetFallbackEnabled(bool enabled);
}

public class AddressLookupRuntimeConfig : IAddressLookupRuntimeConfig
{
    private int _fallbackEnabled = 1;

    public bool FallbackEnabled => Volatile.Read(ref _fallbackEnabled) == 1;

    public void SetFallbackEnabled(bool enabled)
    {
        Interlocked.Exchange(ref _fallbackEnabled, enabled ? 1 : 0);
    }
}

public class AddressLookupMetrics : IAddressLookupMetrics
{
    private long _requests;
    private long _cacheHits;
    private long _cacheMisses;
    private readonly ConcurrentDictionary<string, ProviderMetricState> _providerMetrics = new();

    public void RecordRequest() => Interlocked.Increment(ref _requests);

    public void RecordCacheHit() => Interlocked.Increment(ref _cacheHits);

    public void RecordCacheMiss() => Interlocked.Increment(ref _cacheMisses);

    public void RecordProviderAttempt(string providerName, long elapsedMs, bool success)
    {
        var metric = _providerMetrics.GetOrAdd(providerName, _ => new ProviderMetricState());
        Interlocked.Increment(ref metric.Attempts);
        if (success)
        {
            Interlocked.Increment(ref metric.Successes);
        }
        else
        {
            Interlocked.Increment(ref metric.Failures);
        }

        Interlocked.Add(ref metric.TotalLatencyMs, Math.Max(0, elapsedMs));
    }

    public AddressLookupMetricsDto Snapshot()
    {
        var requests = Interlocked.Read(ref _requests);
        var hits = Interlocked.Read(ref _cacheHits);
        var misses = Interlocked.Read(ref _cacheMisses);

        var providers = _providerMetrics.Select(kvp =>
        {
            var attempts = Interlocked.Read(ref kvp.Value.Attempts);
            var totalLatency = Interlocked.Read(ref kvp.Value.TotalLatencyMs);

            return new AddressProviderMetricsDto
            {
                Provider = kvp.Key,
                Attempts = attempts,
                Successes = Interlocked.Read(ref kvp.Value.Successes),
                Failures = Interlocked.Read(ref kvp.Value.Failures),
                AverageLatencyMs = attempts > 0 ? Math.Round((double)totalLatency / attempts, 2) : 0
            };
        }).OrderBy(p => p.Provider).ToList();

        return new AddressLookupMetricsDto
        {
            Requests = requests,
            CacheHits = hits,
            CacheMisses = misses,
            CacheHitRate = requests > 0 ? Math.Round((double)hits / requests, 4) : 0,
            Providers = providers
        };
    }

    private sealed class ProviderMetricState
    {
        public long Attempts;
        public long Successes;
        public long Failures;
        public long TotalLatencyMs;
    }
}

public class AddressLookupService : IAddressLookupService
{
    private static readonly TimeSpan CacheSlidingExpiration = TimeSpan.FromMinutes(5);
    private static readonly TimeSpan CacheAbsoluteExpiration = TimeSpan.FromMinutes(30);

    private readonly IAddressProvider _provider;
    private readonly IMemoryCache _memoryCache;
    private readonly IAddressLookupMetrics _metrics;

    public AddressLookupService(
        IAddressProvider provider,
        IMemoryCache memoryCache,
        IAddressLookupMetrics metrics)
    {
        _provider = provider;
        _memoryCache = memoryCache;
        _metrics = metrics;
    }

    public Task<IReadOnlyList<AddressSuggestionDto>> AutocompleteAsync(
        string query,
        string? city,
        string? postalCode,
        int limit,
        CancellationToken cancellationToken = default)
    {
        _metrics.RecordRequest();

        var normalizedQuery = query.Trim().ToLowerInvariant();
        var normalizedCity = city?.Trim().ToLowerInvariant() ?? string.Empty;
        var normalizedPostalCode = postalCode?.Trim() ?? string.Empty;
        var normalizedLimit = Math.Clamp(limit, 1, 10);

        var cacheKey = $"address:autocomplete:{normalizedQuery}:{normalizedCity}:{normalizedPostalCode}:{normalizedLimit}";
        if (_memoryCache.TryGetValue(cacheKey, out IReadOnlyList<AddressSuggestionDto>? cached)
            && cached != null)
        {
            _metrics.RecordCacheHit();
            return Task.FromResult(cached);
        }

        _metrics.RecordCacheMiss();
        return SearchAndCacheAsync(
            cacheKey,
            query,
            city,
            postalCode,
            normalizedLimit,
            cancellationToken);
    }

    private async Task<IReadOnlyList<AddressSuggestionDto>> SearchAndCacheAsync(
        string cacheKey,
        string query,
        string? city,
        string? postalCode,
        int limit,
        CancellationToken cancellationToken)
    {
        var results = await _provider.SearchAsync(
            query,
            city,
            postalCode,
            limit,
            cancellationToken);

        _memoryCache.Set(cacheKey, results, new MemoryCacheEntryOptions
        {
            SlidingExpiration = CacheSlidingExpiration,
            AbsoluteExpirationRelativeToNow = CacheAbsoluteExpiration
        });

        return results;
    }
}

public class CompositeAddressProvider : IAddressProvider
{
    private readonly IReadOnlyList<IAddressProvider> _providers;
    private readonly IAddressLookupRuntimeConfig _runtimeConfig;

    public CompositeAddressProvider(
        IEnumerable<IAddressProvider> providers,
        IAddressLookupRuntimeConfig runtimeConfig)
    {
        _providers = providers.ToList();
        _runtimeConfig = runtimeConfig;
    }

    public async Task<IReadOnlyList<AddressSuggestionDto>> SearchAsync(
        string query,
        string? city,
        string? postalCode,
        int limit,
        CancellationToken cancellationToken = default)
    {
        var allowFallback = _runtimeConfig.FallbackEnabled;
        for (var index = 0; index < _providers.Count; index++)
        {
            var provider = _providers[index];
            var result = await provider.SearchAsync(query, city, postalCode, limit, cancellationToken);
            if (result.Count > 0)
            {
                return result;
            }

            if (!allowFallback)
            {
                break;
            }
        }

        return Array.Empty<AddressSuggestionDto>();
    }
}

public class InstrumentedAddressProvider : IAddressProvider
{
    private readonly IAddressProvider _inner;
    private readonly IAddressLookupMetrics _metrics;

    public InstrumentedAddressProvider(IAddressProvider inner, IAddressLookupMetrics metrics)
    {
        _inner = inner;
        _metrics = metrics;
    }

    public async Task<IReadOnlyList<AddressSuggestionDto>> SearchAsync(
        string query,
        string? city,
        string? postalCode,
        int limit,
        CancellationToken cancellationToken = default)
    {
        var name = _inner.GetType().Name;
        var watch = Stopwatch.StartNew();
        try
        {
            var result = await _inner.SearchAsync(query, city, postalCode, limit, cancellationToken);
            watch.Stop();
            _metrics.RecordProviderAttempt(name, watch.ElapsedMilliseconds, result.Count > 0);
            return result;
        }
        catch
        {
            watch.Stop();
            _metrics.RecordProviderAttempt(name, watch.ElapsedMilliseconds, false);
            throw;
        }
    }
}

public class BanAddressProvider : IAddressProvider
{
    private static readonly JsonSerializerOptions JsonOptions = new()
    {
        PropertyNameCaseInsensitive = true
    };

    private readonly HttpClient _httpClient;
    private readonly ILogger<BanAddressProvider> _logger;

    public BanAddressProvider(HttpClient httpClient, ILogger<BanAddressProvider> logger)
    {
        _httpClient = httpClient;
        _logger = logger;
    }

    public async Task<IReadOnlyList<AddressSuggestionDto>> SearchAsync(
        string query,
        string? city,
        string? postalCode,
        int limit,
        CancellationToken cancellationToken = default)
    {
        var trimmedQuery = query.Trim();
        if (trimmedQuery.Length < 3)
        {
            return Array.Empty<AddressSuggestionDto>();
        }

        var encodedQuery = Uri.EscapeDataString(trimmedQuery);
        var encodedCity = Uri.EscapeDataString(city?.Trim() ?? string.Empty);
        var encodedPostalCode = Uri.EscapeDataString(postalCode?.Trim() ?? string.Empty);

        var path = $"search/?q={encodedQuery}&limit={Math.Clamp(limit, 1, 10)}&autocomplete=1";
        if (!string.IsNullOrWhiteSpace(encodedCity))
        {
            path += $"&city={encodedCity}";
        }

        if (!string.IsNullOrWhiteSpace(encodedPostalCode))
        {
            path += $"&postcode={encodedPostalCode}";
        }

        using var response = await _httpClient.GetAsync(path, cancellationToken);
        if (!response.IsSuccessStatusCode)
        {
            _logger.LogWarning(
                "BAN search failed with status {StatusCode} for query '{Query}'",
                (int)response.StatusCode,
                trimmedQuery);
            return Array.Empty<AddressSuggestionDto>();
        }

        await using var stream = await response.Content.ReadAsStreamAsync(cancellationToken);
        var payload = await JsonSerializer.DeserializeAsync<BanSearchResponse>(stream, JsonOptions, cancellationToken);
        if (payload?.Features == null || payload.Features.Count == 0)
        {
            return Array.Empty<AddressSuggestionDto>();
        }

        return payload.Features
            .Where(f => f.Properties != null)
            .Select(f =>
            {
                var props = f.Properties!;
                var coordinates = f.Geometry?.Coordinates;
                var longitude = coordinates is { Count: > 0 } ? coordinates[0] : (double?)null;
                var latitude = coordinates is { Count: > 1 } ? coordinates[1] : (double?)null;

                return new AddressSuggestionDto
                {
                    Label = props.Label ?? string.Empty,
                    StreetNumber = props.HouseNumber,
                    Street = props.Name,
                    PostalCode = props.PostCode,
                    City = props.City,
                    CityCode = props.CityCode,
                    Region = props.Context,
                    Country = "France",
                    CountryCode = "FR",
                    Latitude = latitude,
                    Longitude = longitude,
                    Source = "BAN"
                };
            })
            .Where(s => !string.IsNullOrWhiteSpace(s.Label))
            .ToList();
    }

    private sealed class BanSearchResponse
    {
        [JsonPropertyName("features")]
        public List<BanFeature> Features { get; set; } = new();
    }

    private sealed class BanFeature
    {
        [JsonPropertyName("properties")]
        public BanProperties? Properties { get; set; }

        [JsonPropertyName("geometry")]
        public BanGeometry? Geometry { get; set; }
    }

    private sealed class BanGeometry
    {
        [JsonPropertyName("coordinates")]
        public List<double>? Coordinates { get; set; }
    }

    private sealed class BanProperties
    {
        [JsonPropertyName("label")]
        public string? Label { get; set; }

        [JsonPropertyName("housenumber")]
        public string? HouseNumber { get; set; }

        [JsonPropertyName("name")]
        public string? Name { get; set; }

        [JsonPropertyName("postcode")]
        public string? PostCode { get; set; }

        [JsonPropertyName("city")]
        public string? City { get; set; }

        [JsonPropertyName("citycode")]
        public string? CityCode { get; set; }

        [JsonPropertyName("context")]
        public string? Context { get; set; }
    }
}

public class NominatimAddressProvider : IAddressProvider
{
    private static readonly JsonSerializerOptions JsonOptions = new()
    {
        PropertyNameCaseInsensitive = true
    };

    private readonly HttpClient _httpClient;
    private readonly ILogger<NominatimAddressProvider> _logger;

    public NominatimAddressProvider(HttpClient httpClient, ILogger<NominatimAddressProvider> logger)
    {
        _httpClient = httpClient;
        _logger = logger;
    }

    public async Task<IReadOnlyList<AddressSuggestionDto>> SearchAsync(
        string query,
        string? city,
        string? postalCode,
        int limit,
        CancellationToken cancellationToken = default)
    {
        var trimmedQuery = query.Trim();
        if (trimmedQuery.Length < 3)
        {
            return Array.Empty<AddressSuggestionDto>();
        }

        var expandedQuery = trimmedQuery;
        if (!string.IsNullOrWhiteSpace(postalCode))
        {
            expandedQuery = $"{expandedQuery} {postalCode}";
        }

        if (!string.IsNullOrWhiteSpace(city))
        {
            expandedQuery = $"{expandedQuery} {city}";
        }

        expandedQuery = $"{expandedQuery} France";
        var encoded = Uri.EscapeDataString(expandedQuery);
        var path = $"search?format=jsonv2&addressdetails=1&limit={Math.Clamp(limit, 1, 10)}&q={encoded}";

        using var response = await _httpClient.GetAsync(path, cancellationToken);
        if (!response.IsSuccessStatusCode)
        {
            _logger.LogWarning(
                "Nominatim search failed with status {StatusCode} for query '{Query}'",
                (int)response.StatusCode,
                trimmedQuery);
            return Array.Empty<AddressSuggestionDto>();
        }

        await using var stream = await response.Content.ReadAsStreamAsync(cancellationToken);
        var payload = await JsonSerializer.DeserializeAsync<List<NominatimItem>>(stream, JsonOptions, cancellationToken)
            ?? new List<NominatimItem>();

        return payload.Select(p => new AddressSuggestionDto
        {
            Label = p.DisplayName ?? string.Empty,
            StreetNumber = p.Address?.HouseNumber,
            Street = p.Address?.Road,
            PostalCode = p.Address?.Postcode,
            City = p.Address?.City ?? p.Address?.Town ?? p.Address?.Village,
            Region = p.Address?.State,
            Country = p.Address?.Country ?? "France",
            CountryCode = (p.Address?.CountryCode ?? "fr").ToUpperInvariant(),
            Latitude = p.Lat,
            Longitude = p.Lon,
            Source = "Nominatim"
        })
        .Where(p => !string.IsNullOrWhiteSpace(p.Label))
        .ToList();
    }

    private sealed class NominatimItem
    {
        [JsonPropertyName("display_name")]
        public string? DisplayName { get; set; }

        [JsonPropertyName("lat")]
        [JsonConverter(typeof(FlexibleDoubleConverter))]
        public double? Lat { get; set; }

        [JsonPropertyName("lon")]
        [JsonConverter(typeof(FlexibleDoubleConverter))]
        public double? Lon { get; set; }

        [JsonPropertyName("address")]
        public NominatimAddress? Address { get; set; }
    }

    private sealed class NominatimAddress
    {
        [JsonPropertyName("house_number")]
        public string? HouseNumber { get; set; }

        [JsonPropertyName("road")]
        public string? Road { get; set; }

        [JsonPropertyName("postcode")]
        public string? Postcode { get; set; }

        [JsonPropertyName("city")]
        public string? City { get; set; }

        [JsonPropertyName("town")]
        public string? Town { get; set; }

        [JsonPropertyName("village")]
        public string? Village { get; set; }

        [JsonPropertyName("state")]
        public string? State { get; set; }

        [JsonPropertyName("country")]
        public string? Country { get; set; }

        [JsonPropertyName("country_code")]
        public string? CountryCode { get; set; }
    }

    private sealed class FlexibleDoubleConverter : JsonConverter<double?>
    {
        public override double? Read(ref Utf8JsonReader reader, Type typeToConvert, JsonSerializerOptions options)
        {
            if (reader.TokenType == JsonTokenType.Number)
            {
                return reader.GetDouble();
            }

            if (reader.TokenType == JsonTokenType.String
                && double.TryParse(reader.GetString(), out var parsed))
            {
                return parsed;
            }

            return null;
        }

        public override void Write(Utf8JsonWriter writer, double? value, JsonSerializerOptions options)
        {
            if (value.HasValue)
            {
                writer.WriteNumberValue(value.Value);
            }
            else
            {
                writer.WriteNullValue();
            }
        }
    }
}
