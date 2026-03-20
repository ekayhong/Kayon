using Kayon.BackOffice.Application.DTOs;
using Kayon.BackOffice.Application.Interfaces;
using Kayon.BackOffice.Application.Models;

namespace Kayon.BackOffice.Infrastructure.Http;

public class UserHttpService(IHttpClientFactory httpClientFactory)
    : BaseHttpService(httpClientFactory), IUserService
{
    public Task<PagedResult<UserDto>> GetAllAsync(int page = 1, int pageSize = 20, CancellationToken ct = default)
        => GetAsync<PagedResult<UserDto>>($"api/users?page={page}&pageSize={pageSize}", ct)!;

    public Task<UserDto?> GetByIdAsync(string id, CancellationToken ct = default)
        => GetAsync<UserDto>($"api/users/{id}", ct);

    public Task<UserDto> SetActiveStatusAsync(string id, bool isActive, CancellationToken ct = default)
        => PutAsync<UserDto>($"api/users/{id}/status", new UpdateUserStatusDto(isActive), ct)!;
}
