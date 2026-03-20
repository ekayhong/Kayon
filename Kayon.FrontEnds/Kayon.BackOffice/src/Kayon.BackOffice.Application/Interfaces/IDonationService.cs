using Kayon.BackOffice.Application.DTOs;
using Kayon.BackOffice.Application.Models;

namespace Kayon.BackOffice.Application.Interfaces;

public interface IDonationService
{
    Task<PagedResult<DonationDto>> GetAllAsync(int page = 1, int pageSize = 20, CancellationToken ct = default);
    Task<DonationDto?> GetByIdAsync(string id, CancellationToken ct = default);
}
