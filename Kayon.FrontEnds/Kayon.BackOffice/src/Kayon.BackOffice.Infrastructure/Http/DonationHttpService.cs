using System.Text.Json.Serialization;
using Kayon.BackOffice.Application.DTOs;
using Kayon.BackOffice.Application.Interfaces;
using Kayon.BackOffice.Application.Models;

namespace Kayon.BackOffice.Infrastructure.Http;

public class DonationHttpService(IHttpClientFactory httpClientFactory)
    : BaseHttpService(httpClientFactory), IDonationService
{
    protected override string ClientName => "KayonBillingApi";

    public async Task<PagedResult<DonationDto>> GetAllAsync(int page = 1, int pageSize = 20, CancellationToken ct = default)
    {
        var list = await GetAsync<List<BillingDonationResponse>>("donation/donations", ct) ?? [];
        var dtos = list.Select(d => new DonationDto(
            d.Id,
            d.CustomerEmail,
            d.AmountMinor / 100m,
            d.Currency,
            d.Status,
            d.CreatedAtUtc
        )).ToList();
        return new PagedResult<DonationDto> { Items = dtos, TotalCount = dtos.Count, Page = 1, PageSize = dtos.Count };
    }

    public Task<DonationDto?> GetByIdAsync(string id, CancellationToken ct = default)
        => GetAsync<DonationDto>($"donation/donations/{id}", ct);

    private record BillingDonationResponse(
        [property: JsonPropertyName("id")] string Id,
        [property: JsonPropertyName("customerEmail")] string? CustomerEmail,
        [property: JsonPropertyName("amountMinor")] long AmountMinor,
        [property: JsonPropertyName("currency")] string Currency,
        [property: JsonPropertyName("status")] string Status,
        [property: JsonPropertyName("createdAtUtc")] DateTime CreatedAtUtc
    );
}
