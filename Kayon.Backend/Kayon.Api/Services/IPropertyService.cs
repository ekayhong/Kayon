// Interface IPropertyService
// Définit les opérations CRUD pour les propriétés immobilières

using Kayon.Api.Models;

namespace Kayon.Api.Services;

public interface IPropertyService
{
    Task<IEnumerable<Property>> GetAllAsync();
    Task<Property?> GetByIdAsync(string id);
    Task<IReadOnlyList<PotentialProspectMatch>> GetPotentialProspectsAsync(string propertyId);
    Task<string> PreviewPropertyCodeAsync(string agencyId, PropertyType propertyType, TransactionType transactionType);
    Task<string> ReservePropertyCodeAsync(string agencyId, PropertyType propertyType, TransactionType transactionType);
    Task<Property> CreateAsync(Property property);
    Task<bool> UpdateAsync(string id, Property property);
    Task<bool> DeleteAsync(string id);
    Task<PagedResult<Property>> GetPagedAsync(
        int page,
        int pageSize,
        string? search,
        PropertyStatus? status,
        TransactionType? transactionType,
        string? agencyId = null,
        IEnumerable<string>? allowedAgencyIds = null,
        bool apartment = false,
        bool house = false,
        bool land = false,
        bool commercial = false,
        bool parking = false,
        bool building = false,
        bool office = false,
        bool other = false,
        bool compact = false);
}
