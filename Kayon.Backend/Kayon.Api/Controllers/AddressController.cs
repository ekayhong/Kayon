using Kayon.Api.DTOs;
using Kayon.Api.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Kayon.Api.Controllers;

[ApiController]
[Route("api/address")]
[Authorize]
public class AddressController : ControllerBase
{
    private readonly IAddressLookupService _addressLookupService;
    private readonly IAddressLookupMetrics _addressLookupMetrics;
    private readonly IAddressLookupRuntimeConfig _runtimeConfig;

    public AddressController(
        IAddressLookupService addressLookupService,
        IAddressLookupMetrics addressLookupMetrics,
        IAddressLookupRuntimeConfig runtimeConfig)
    {
        _addressLookupService = addressLookupService;
        _addressLookupMetrics = addressLookupMetrics;
        _runtimeConfig = runtimeConfig;
    }

    [HttpGet("autocomplete")]
    public async Task<ActionResult<AddressAutocompleteResponseDto>> Autocomplete(
        [FromQuery] string q,
        [FromQuery] string? city,
        [FromQuery] string? postalCode,
        [FromQuery] int limit = 8,
        CancellationToken cancellationToken = default)
    {
        if (string.IsNullOrWhiteSpace(q) || q.Trim().Length < 3)
        {
            return BadRequest(new { message = "Le parametre q doit contenir au moins 3 caracteres." });
        }

        var suggestions = await _addressLookupService.AutocompleteAsync(
            q,
            city,
            postalCode,
            Math.Clamp(limit, 1, 10),
            cancellationToken);

        return Ok(new AddressAutocompleteResponseDto
        {
            Suggestions = suggestions.ToList()
        });
    }

    [HttpGet("metrics")]
    public ActionResult<AddressLookupMetricsDto> Metrics()
    {
        return Ok(_addressLookupMetrics.Snapshot());
    }

    [HttpGet("config")]
    public ActionResult<AddressLookupConfigDto> GetConfig()
    {
        return Ok(new AddressLookupConfigDto
        {
            FallbackEnabled = _runtimeConfig.FallbackEnabled
        });
    }

    [HttpPut("config")]
    public ActionResult<AddressLookupConfigDto> UpdateConfig(
        [FromBody] UpdateAddressLookupConfigRequestDto request)
    {
        _runtimeConfig.SetFallbackEnabled(request.FallbackEnabled);

        return Ok(new AddressLookupConfigDto
        {
            FallbackEnabled = _runtimeConfig.FallbackEnabled
        });
    }
}