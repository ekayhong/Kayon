namespace Kayon.Api.DTOs;

public class AddressSuggestionDto
{
    public string Label { get; set; } = string.Empty;
    public string? StreetNumber { get; set; }
    public string? Street { get; set; }
    public string? PostalCode { get; set; }
    public string? City { get; set; }
    public string? CityCode { get; set; }
    public string? Region { get; set; }
    public string Country { get; set; } = "France";
    public string CountryCode { get; set; } = "FR";
    public double? Latitude { get; set; }
    public double? Longitude { get; set; }
    public string Source { get; set; } = "BAN";
}

public class AddressAutocompleteResponseDto
{
    public List<AddressSuggestionDto> Suggestions { get; set; } = new();
}

public class AddressProviderMetricsDto
{
    public string Provider { get; set; } = string.Empty;
    public long Attempts { get; set; }
    public long Successes { get; set; }
    public long Failures { get; set; }
    public double AverageLatencyMs { get; set; }
}

public class AddressLookupMetricsDto
{
    public long Requests { get; set; }
    public long CacheHits { get; set; }
    public long CacheMisses { get; set; }
    public double CacheHitRate { get; set; }
    public List<AddressProviderMetricsDto> Providers { get; set; } = new();
}

public class AddressLookupConfigDto
{
    public bool FallbackEnabled { get; set; }
}

public class UpdateAddressLookupConfigRequestDto
{
    public bool FallbackEnabled { get; set; }
}