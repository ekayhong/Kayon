using Kayon.BackOffice.Application.DTOs;
using Kayon.BackOffice.Application.Models;

namespace Kayon.BackOffice.Application.Interfaces;

public interface IUserService
{
    Task<PagedResult<UserDto>> GetAllAsync(int page = 1, int pageSize = 20, CancellationToken ct = default);
    Task<UserDto?> GetByIdAsync(string id, CancellationToken ct = default);
    Task<UserDto> SetActiveStatusAsync(string id, bool isActive, CancellationToken ct = default);
}
