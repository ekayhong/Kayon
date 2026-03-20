using Kayon.BackOffice.Application.DTOs;
using Kayon.BackOffice.Application.Models;

namespace Kayon.BackOffice.Application.Interfaces;

public interface IAgencyService
{
    Task<PagedResult<AgencyDto>> GetAllAsync(int page = 1, int pageSize = 20, CancellationToken ct = default);
    Task<AgencyDto?> GetByIdAsync(string id, CancellationToken ct = default);
    Task<AgencyDto> CreateAsync(CreateAgencyDto dto, CancellationToken ct = default);
    Task<AgencyDto> UpdateAsync(string id, UpdateAgencyDto dto, CancellationToken ct = default);
    Task DeleteAsync(string id, CancellationToken ct = default);
}
