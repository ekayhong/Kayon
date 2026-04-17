using Kayon.Api.Models;

namespace Kayon.Api.Services;

public interface IPropertyProspectCounter
{
    Task PopulatePotentialProspectsAsync(IEnumerable<Property> properties);

    Task InvalidateAgencyAsync(string? agencyId);

    Task InvalidatePropertyAsync(Property property);

    Task RemovePropertyAsync(string propertyId);
}