// Implémentation ContactService
// Gère les opérations CRUD pour les contacts

using Kayon.Api.Models;
using MongoDB.Bson;
using MongoDB.Driver;

namespace Kayon.Api.Services;

public class ContactService : IContactService
{
    private readonly IMongoCollection<Contact> _contacts;
    private readonly IMongoCollection<Property> _properties;
    private readonly IMongoCollection<Agency> _agencies;
    private readonly IMongoCollection<BsonDocument> _sequences;
    private readonly ISequenceService _sequenceService;
    private readonly IPropertyProspectCounter _propertyProspectCounter;
    private readonly ILogger<ContactService> _logger;

    public ContactService(
        IMongoDatabase database,
        ISequenceService sequenceService,
        IPropertyProspectCounter propertyProspectCounter,
        ILogger<ContactService> logger)
    {
        _contacts = database.GetCollection<Contact>("contacts");
        _properties = database.GetCollection<Property>("properties");
        _agencies = database.GetCollection<Agency>("agencies");
        _sequences = database.GetCollection<BsonDocument>("sequences");
        _sequenceService = sequenceService;
        _propertyProspectCounter = propertyProspectCounter;
        _logger = logger;
    }

    public async Task<IEnumerable<Contact>> GetAllAsync()
    {
        return await _contacts.Find(_ => true).ToListAsync();
    }

    public async Task<Contact?> GetByIdAsync(string id)
    {
        if (!ObjectId.TryParse(id, out _))
        {
            return null;
        }

        return await _contacts.Find(c => c.Id == id).FirstOrDefaultAsync();
    }

    public async Task<Contact> CreateAsync(Contact contact)
    {
        if (!ObjectId.TryParse(contact.Id, out _))
        {
            contact.Id = ObjectId.GenerateNewId().ToString();
        }

        if (!ObjectId.TryParse(contact.CreatedBy, out _))
        {
            contact.CreatedBy = ObjectId.GenerateNewId().ToString();
        }

        if (!string.IsNullOrWhiteSpace(contact.UpdatedBy) &&
            !ObjectId.TryParse(contact.UpdatedBy, out _))
        {
            contact.UpdatedBy = null;
        }

        if (string.IsNullOrWhiteSpace(contact.ContactCode) ||
            !await IsContactCodeAvailableAsync(contact.ContactCode))
        {
            contact.ContactCode = await GenerateContactCodeAsync(contact);
        }

        contact.CreatedAt = DateTime.UtcNow;
        contact.UpdatedAt = DateTime.UtcNow;
        await _contacts.InsertOneAsync(contact);
        await RefreshProspectReadModelForAgencyAsync(contact.AgencyId);

        await SyncLinkedPropertiesForOwnerAsync(
            contact,
            previousLinkedPropertyIds: null,
            previousHadOwnerRole: false);

        return contact;
    }

    public async Task<string> ReserveContactCodeAsync(string agencyId)
    {
        var contact = new Contact
        {
            AgencyId = agencyId
        };

        return await GenerateContactCodeAsync(contact);
    }

    public async Task<string> PreviewContactCodeAsync(string agencyId)
    {
        var contact = new Contact
        {
            AgencyId = agencyId
        };

        return await PeekContactCodeAsync(contact);
    }

    public async Task<bool> UpdateAsync(string id, Contact contact)
    {
        if (!ObjectId.TryParse(id, out _))
        {
            return false;
        }

        var existing = await _contacts.Find(c => c.Id == id).FirstOrDefaultAsync();
        if (existing is null) return false;

        // Always persist the existing Mongo identifier to avoid ObjectId
        // serialization errors when the payload carries an empty/invalid Id.
        contact.Id = existing.Id;

        // Keep immutable audit fields stable and ensure valid ObjectId payloads.
        contact.CreatedAt = existing.CreatedAt;
        contact.CreatedBy = ObjectId.TryParse(existing.CreatedBy, out _)
            ? existing.CreatedBy
            : (ObjectId.TryParse(contact.CreatedBy, out _)
                ? contact.CreatedBy
                : ObjectId.GenerateNewId().ToString());

        if (!string.IsNullOrWhiteSpace(contact.UpdatedBy) &&
            !ObjectId.TryParse(contact.UpdatedBy, out _))
        {
            contact.UpdatedBy = null;
        }

        if (string.IsNullOrWhiteSpace(contact.ContactCode))
        {
            contact.ContactCode = existing.ContactCode;
        }

        if (string.IsNullOrWhiteSpace(contact.ContactCode))
        {
            contact.ContactCode = await GenerateContactCodeAsync(contact);
        }

        contact.UpdatedAt = DateTime.UtcNow;
        var result = await _contacts.ReplaceOneAsync(c => c.Id == id, contact);

        if (result.MatchedCount > 0)
        {
            var previousHadOwnerRole = HasOwnerRole(existing);
            await RefreshProspectReadModelForAgencyAsync(existing.AgencyId);
            if (!string.Equals(existing.AgencyId, contact.AgencyId, StringComparison.Ordinal))
            {
                await RefreshProspectReadModelForAgencyAsync(contact.AgencyId);
            }
            await SyncLinkedPropertiesForOwnerAsync(
                contact,
                previousLinkedPropertyIds: existing.LinkedPropertyIds,
                previousHadOwnerRole: previousHadOwnerRole);
        }

        return result.MatchedCount > 0;
    }

    public async Task<bool> DeleteAsync(string id)
    {
        if (!ObjectId.TryParse(id, out _))
        {
            return false;
        }

        var existing = await _contacts.Find(c => c.Id == id).FirstOrDefaultAsync();
        var result = await _contacts.DeleteOneAsync(c => c.Id == id);
        if (result.DeletedCount > 0)
        {
            await RefreshProspectReadModelForAgencyAsync(existing?.AgencyId);
        }
        return result.DeletedCount > 0;
    }

    private async Task RefreshProspectReadModelForAgencyAsync(string? agencyId)
    {
        try
        {
            await _propertyProspectCounter.InvalidateAgencyAsync(agencyId);
        }
        catch (Exception ex)
        {
            _logger.LogWarning(
                ex,
                "Failed to refresh prospect read model for agency {AgencyId}",
                agencyId);
        }
    }

    public async Task<PagedResult<Contact>> GetPagedAsync(
        int page, 
        int pageSize, 
        string? search, 
        ContactType? contactType,
        string? agencyId = null,
        IEnumerable<string>? allowedAgencyIds = null,
        double? minPrice = null,
        double? maxPrice = null,
        bool compact = false)
    {
        agencyId = NormalizeAgencyId(agencyId);
        var normalizedAllowedAgencyIds = (allowedAgencyIds ?? Enumerable.Empty<string>())
            .Select(id => id?.Trim())
            .Where(id => !string.IsNullOrWhiteSpace(id) && ObjectId.TryParse(id, out _))
            .Distinct(StringComparer.Ordinal)
            .ToList();
        
        var filterBuilder = Builders<Contact>.Filter;
        var filters = new List<FilterDefinition<Contact>>();

        if (normalizedAllowedAgencyIds.Count == 0)
        {
            filters.Add(filterBuilder.Where(_ => false));
        }

        // Filtre par agence si fourni
        if (!string.IsNullOrEmpty(agencyId))
        {
            if (!ObjectId.TryParse(agencyId, out var agencyObjectId))
            {
                filters.Add(filterBuilder.Where(_ => false));
            }
            else
            {
                if (normalizedAllowedAgencyIds.Count > 0 && !normalizedAllowedAgencyIds.Contains(agencyId, StringComparer.Ordinal))
                {
                    filters.Add(filterBuilder.Where(_ => false));
                }
                else
                {
                    filters.Add(filterBuilder.Eq("agencyId", agencyObjectId));
                }
            }
        }
        else if (normalizedAllowedAgencyIds.Count > 0)
        {
            var allowedObjectIds = normalizedAllowedAgencyIds.Select(ObjectId.Parse).ToList();
            filters.Add(filterBuilder.In("agencyId", allowedObjectIds));
        }

        // Filtre par type de contact
        if (contactType.HasValue)
        {
            filters.Add(filterBuilder.AnyEq(c => c.Roles, contactType.Value));
        }

        // Filtre par prix (budget pour acheteurs, capacité mensuelle pour locataires)
        if (minPrice.HasValue || maxPrice.HasValue)
        {
            var priceFilters = new List<FilterDefinition<Contact>>();
            
            // Filtre pour les acheteurs (BuyerProfile.BudgetMax >= minPrice ET BudgetMin <= maxPrice)
            if (minPrice.HasValue && maxPrice.HasValue)
            {
                priceFilters.Add(filterBuilder.And(
                    filterBuilder.Gte("BuyerProfile.BudgetMax", minPrice.Value),
                    filterBuilder.Lte("BuyerProfile.BudgetMin", maxPrice.Value)
                ));
            }
            else if (minPrice.HasValue)
            {
                priceFilters.Add(filterBuilder.Gte("BuyerProfile.BudgetMax", minPrice.Value));
            }
            else if (maxPrice.HasValue)
            {
                priceFilters.Add(filterBuilder.Lte("BuyerProfile.BudgetMin", maxPrice.Value));
            }
            
            // Filtre pour les locataires (TenantProfile.MonthlyCapacity dans la plage)
            if (minPrice.HasValue && maxPrice.HasValue)
            {
                priceFilters.Add(filterBuilder.And(
                    filterBuilder.Gte("TenantProfile.MonthlyCapacity", minPrice.Value),
                    filterBuilder.Lte("TenantProfile.MonthlyCapacity", maxPrice.Value)
                ));
            }
            else if (minPrice.HasValue)
            {
                priceFilters.Add(filterBuilder.Gte("TenantProfile.MonthlyCapacity", minPrice.Value));
            }
            else if (maxPrice.HasValue)
            {
                priceFilters.Add(filterBuilder.Lte("TenantProfile.MonthlyCapacity", maxPrice.Value));
            }
            
            // Appliquer le filtre OR (soit acheteur, soit locataire)
            if (priceFilters.Any())
            {
                filters.Add(filterBuilder.Or(priceFilters));
            }
        }

        // Recherche textuelle
        if (!string.IsNullOrWhiteSpace(search))
        {
            var regex = new MongoDB.Bson.BsonRegularExpression(search, "i");
            filters.Add(filterBuilder.Or(
                filterBuilder.Regex(c => c.ContactCode, regex),
                filterBuilder.Regex(c => c.FirstName, regex),
                filterBuilder.Regex(c => c.LastName, regex),
                filterBuilder.Regex(c => c.Email, regex)
            ));
        }

        var filter = filters.Any() 
            ? filterBuilder.And(filters) 
            : filterBuilder.Empty;
        
        var totalCount = await _contacts.CountDocumentsAsync(filter);
        
        var itemsQuery = _contacts
            .Find(filter)
            .Sort(Builders<Contact>.Sort.Descending(c => c.CreatedAt))
            .Skip((page - 1) * pageSize)
            .Limit(pageSize);

        List<Contact> items;
        if (compact)
        {
            items = await itemsQuery
                .Project(c => new Contact
                {
                    Id = c.Id,
                    ContactCode = c.ContactCode,
                    AgencyId = c.AgencyId,
                    Roles = c.Roles,
                    RelationStatus = c.RelationStatus,
                    Source = c.Source,
                    PreferredContactMethod = c.PreferredContactMethod,
                    FirstName = c.FirstName,
                    LastName = c.LastName,
                    Email = c.Email,
                    PhoneNumbers = c.PhoneNumbers,
                    Tags = c.Tags,
                    TrustScore = c.TrustScore,
                    LinkedPropertyIds = c.LinkedPropertyIds,
                    LinkedDealIds = c.LinkedDealIds,
                    MatchScore = c.MatchScore,
                    HeatScore = c.HeatScore,
                    LastInteractionDate = c.LastInteractionDate,
                    CreatedAt = c.CreatedAt,
                    UpdatedAt = c.UpdatedAt
                })
                .ToListAsync();
        }
        else
        {
            items = await itemsQuery.ToListAsync();
        }

        return new PagedResult<Contact>
        {
            Items = items,
            TotalCount = (int)totalCount,
            Page = page,
            PageSize = pageSize
        };
    }

    private static string? NormalizeAgencyId(string? agencyId)
    {
        var normalized = agencyId?.Trim();
        return string.IsNullOrEmpty(normalized) ? null : normalized;
    }

    private async Task<string> GenerateContactCodeAsync(Contact contact)
    {
        if (string.IsNullOrWhiteSpace(contact.AgencyId))
        {
            throw new InvalidOperationException("AgencyId est obligatoire pour générer la référence du contact.");
        }

        var agency = await _agencies.Find(a => a.Id == contact.AgencyId).FirstOrDefaultAsync();
        if (agency is null)
        {
            throw new InvalidOperationException($"Agence introuvable pour AgencyId '{contact.AgencyId}'.");
        }

        var agencyCode = NormalizeAgencyCode(agency.Code);
        var currentYear = DateTime.UtcNow.Year;
        var sequenceName = $"contact:{agencyCode}:{currentYear}";

        for (var attempt = 0; attempt < 5; attempt++)
        {
            var sequenceValue = await _sequenceService.GetNextSequenceAsync(sequenceName);
            var sequenceCode = sequenceValue.ToString("D4");
            var contactCode = $"{agencyCode}-CT-{sequenceCode}";

            var alreadyExists = await _contacts.Find(c => c.ContactCode == contactCode).AnyAsync();
            if (!alreadyExists)
            {
                return contactCode;
            }

            _logger.LogWarning(
                "ContactCode collision détectée pour {ContactCode}. Tentative {Attempt}/5.",
                contactCode,
                attempt + 1);
        }

        throw new InvalidOperationException("Impossible de générer une référence unique pour ce contact.");
    }

    private async Task<bool> IsContactCodeAvailableAsync(string? contactCode)
    {
        if (string.IsNullOrWhiteSpace(contactCode))
        {
            return false;
        }

        return !await _contacts.Find(c => c.ContactCode == contactCode).AnyAsync();
    }

    private async Task<string> PeekContactCodeAsync(Contact contact)
    {
        if (string.IsNullOrWhiteSpace(contact.AgencyId))
        {
            throw new InvalidOperationException("AgencyId est obligatoire pour prévisualiser la référence du contact.");
        }

        var agency = await _agencies.Find(a => a.Id == contact.AgencyId).FirstOrDefaultAsync();
        if (agency is null)
        {
            throw new InvalidOperationException($"Agence introuvable pour AgencyId '{contact.AgencyId}'.");
        }

        var agencyCode = NormalizeAgencyCode(agency.Code);
        var currentYear = DateTime.UtcNow.Year;
        var sequenceName = $"contact:{agencyCode}:{currentYear}";

        var sequenceDoc = await _sequences
            .Find(Builders<BsonDocument>.Filter.Eq("_id", sequenceName))
            .FirstOrDefaultAsync();

        var currentSequence = 0;
        if (sequenceDoc != null && sequenceDoc.TryGetValue("sequence", out var sequenceValue))
        {
            currentSequence = sequenceValue.ToInt32();
        }

        for (var offset = 1; offset <= 50; offset++)
        {
            var sequenceCode = (currentSequence + offset).ToString("D4");
            var contactCode = $"{agencyCode}-CT-{sequenceCode}";

            var alreadyExists = await _contacts.Find(c => c.ContactCode == contactCode).AnyAsync();
            if (!alreadyExists)
            {
                return contactCode;
            }
        }

        throw new InvalidOperationException("Impossible de prévisualiser une référence disponible pour ce contact.");
    }

    private static string NormalizeAgencyCode(string? agencyCode)
    {
        if (string.IsNullOrWhiteSpace(agencyCode))
        {
            return "AGN";
        }

        var normalized = new string(agencyCode
            .Trim()
            .ToUpperInvariant()
            .Where(char.IsLetterOrDigit)
            .ToArray());

        return string.IsNullOrWhiteSpace(normalized) ? "AGN" : normalized;
    }

    private static bool HasOwnerRole(Contact contact)
    {
        // Seller is accepted as owner-equivalent for legacy datasets.
        return contact.Roles.Contains(ContactType.Owner) ||
               contact.Roles.Contains(ContactType.Seller);
    }

    private static List<string> NormalizePropertyIds(IEnumerable<string>? propertyIds)
    {
        if (propertyIds is null)
        {
            return new List<string>();
        }

        return propertyIds
            .Where(id => !string.IsNullOrWhiteSpace(id) && ObjectId.TryParse(id, out _))
            .Select(id => id.Trim())
            .Distinct(StringComparer.Ordinal)
            .ToList();
    }

    private async Task SyncLinkedPropertiesForOwnerAsync(
        Contact contact,
        IEnumerable<string>? previousLinkedPropertyIds,
        bool previousHadOwnerRole)
    {
        if (!ObjectId.TryParse(contact.Id, out _))
        {
            return;
        }

        var hadOwnerRole = previousHadOwnerRole;
        var hasOwnerRole = HasOwnerRole(contact);

        var previousIds = hadOwnerRole
            ? NormalizePropertyIds(previousLinkedPropertyIds)
            : new List<string>();
        var nextIds = hasOwnerRole
            ? NormalizePropertyIds(contact.LinkedPropertyIds)
            : new List<string>();

        var toAssign = nextIds;
        var toClear = previousIds.Except(nextIds, StringComparer.Ordinal).ToList();

        if (toAssign.Count > 0)
        {
            var assignFilter = Builders<Property>.Filter.In(p => p.Id, toAssign);
            var ownerDisplayName = contact.FullName;
            var assignUpdate = Builders<Property>.Update
                .Set(p => p.Owner, contact.Id)
                .Set(p => p.OwnerContactId, contact.Id)
                .Set(p => p.UpdatedAt, DateTime.UtcNow)
                .Set("ownerDisplayName", ownerDisplayName);

            await _properties.UpdateManyAsync(assignFilter, assignUpdate);
        }

        if (toClear.Count > 0)
        {
            var clearFilter = Builders<Property>.Filter.And(
                Builders<Property>.Filter.In(p => p.Id, toClear),
                Builders<Property>.Filter.Or(
                    Builders<Property>.Filter.Eq(p => p.OwnerContactId, contact.Id),
                    Builders<Property>.Filter.Eq(p => p.Owner, contact.Id)));

            var clearUpdate = Builders<Property>.Update
                .Set(p => p.Owner, null)
                .Set(p => p.OwnerContactId, null)
                .Set(p => p.UpdatedAt, DateTime.UtcNow)
                .Unset("ownerDisplayName");

            await _properties.UpdateManyAsync(clearFilter, clearUpdate);
        }
    }
}
