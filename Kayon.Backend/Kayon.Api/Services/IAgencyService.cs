using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using Kayon.Api.Models;

namespace Kayon.Api.Services
{
    /// <summary>
    /// Service for managing agencies.
    /// </summary>
    public interface IAgencyService
    {
        Task<IEnumerable<Agency>> GetAllAsync();
        Task<Agency> GetByIdAsync(string id);
        Task<string> ReserveNextAgencyCodeAsync();
        Task<Agency> CreateAsync(Agency agency);
        Task<bool> UpdateAsync(string id, Agency agency);
        Task<bool> UpdateLogoUrlAsync(string id, string? logoUrl);
        Task<bool> DeleteAsync(string id);

        // Pagination et recherche
        Task<PagedResult<Agency>> GetPagedAsync(int page, int pageSize, string? search);
    }
}
