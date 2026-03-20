using Kayon.BackOffice.Application.DTOs;
using Kayon.BackOffice.Application.Interfaces;
using Kayon.BackOffice.Application.Models;

namespace Kayon.BackOffice.Infrastructure.Http;

public class AgencyHttpService(IHttpClientFactory httpClientFactory)
    : BaseHttpService(httpClientFactory), IAgencyService
{
    public Task<PagedResult<AgencyDto>> GetAllAsync(int page = 1, int pageSize = 20, CancellationToken ct = default)
        => GetAsync<PagedResult<AgencyDto>>($"api/agencies?page={page}&pageSize={pageSize}", ct)!;

    public Task<AgencyDto?> GetByIdAsync(string id, CancellationToken ct = default)
        => GetAsync<AgencyDto>($"api/agencies/{id}", ct);

    public Task<AgencyDto> CreateAsync(CreateAgencyDto dto, CancellationToken ct = default)
        => PostAsync<AgencyDto>("api/agencies", dto, ct)!;

    public Task<AgencyDto> UpdateAsync(string id, UpdateAgencyDto dto, CancellationToken ct = default)
        => PutAsync<AgencyDto>($"api/agencies/{id}", dto, ct)!;

    public async Task DeleteAsync(string id, CancellationToken ct = default)
        => await DeleteRequestAsync($"api/agencies/{id}", ct);
}
