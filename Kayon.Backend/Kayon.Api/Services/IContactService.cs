// Interface IContactService
// Définit les opérations CRUD pour les contacts

using Kayon.Api.Models;

namespace Kayon.Api.Services;

public interface IContactService
{
    Task<IEnumerable<Contact>> GetAllAsync();
    Task<Contact?> GetByIdAsync(string id);
    Task<string> PreviewContactCodeAsync(string agencyId);
    Task<string> ReserveContactCodeAsync(string agencyId);
    Task<Contact> CreateAsync(Contact contact);
    Task<bool> UpdateAsync(string id, Contact contact);
    Task<bool> DeleteAsync(string id);
    Task<PagedResult<Contact>> GetPagedAsync(int page, int pageSize, string? search, ContactType? contactType, string? agencyId = null, IEnumerable<string>? allowedAgencyIds = null, double? minPrice = null, double? maxPrice = null, bool compact = false);
}
