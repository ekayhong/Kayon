// Implémentation PropertyService
// Gère les opérations CRUD pour les propriétés immobilières

using Kayon.Api.Localization;
using Kayon.Api.Models;
using MongoDB.Bson;
using MongoDB.Driver;

namespace Kayon.Api.Services;

public class PropertyService : IPropertyService
{
    private readonly IMongoCollection<Property> _properties;
    private readonly IMongoCollection<Contact> _contacts;
    private readonly IMongoCollection<Agency> _agencies;
    private readonly IMongoCollection<BsonDocument> _sequences;
    private readonly ISequenceService _sequenceService;
    private readonly IDemembrementCalculator _demembrementCalculator;
    private readonly ILocalizationService _localizationService;
    private readonly IPropertyProspectCounter _propertyProspectCounter;
    private readonly ILogger<PropertyService> _logger;

    public PropertyService(
        IMongoDatabase database,
        ISequenceService sequenceService,
        IDemembrementCalculator demembrementCalculator,
        ILocalizationService localizationService,
        IPropertyProspectCounter propertyProspectCounter,
        ILogger<PropertyService> logger)
    {
        _properties = database.GetCollection<Property>("properties");
        _contacts = database.GetCollection<Contact>("contacts");
        _agencies = database.GetCollection<Agency>("agencies");
        _sequences = database.GetCollection<BsonDocument>("sequences");
        _sequenceService = sequenceService;
        _demembrementCalculator = demembrementCalculator;
        _localizationService = localizationService;
        _propertyProspectCounter = propertyProspectCounter;
        _logger = logger;
    }

    public async Task<IEnumerable<Property>> GetAllAsync()
    {
        var items = await _properties.Find(_ => true).ToListAsync();
        foreach (var item in items)
        {
            await _demembrementCalculator.ApplyValuationAsync(item);
        }

        await _propertyProspectCounter.PopulatePotentialProspectsAsync(items);

        return items;
    }

    public async Task<Property?> GetByIdAsync(string id)
    {
        if (!ObjectId.TryParse(id, out _))
        {
            return null;
        }

        var property = await _properties.Find(p => p.Id == id).FirstOrDefaultAsync();
        if (property is not null)
        {
            await _demembrementCalculator.ApplyValuationAsync(property);
            await _propertyProspectCounter.PopulatePotentialProspectsAsync(new[] { property });
        }

        return property;
    }

    public async Task<IReadOnlyList<PotentialProspectMatch>> GetPotentialProspectsAsync(string propertyId)
    {
        if (!ObjectId.TryParse(propertyId, out _))
        {
            return Array.Empty<PotentialProspectMatch>();
        }

        var property = await _properties.Find(p => p.Id == propertyId).FirstOrDefaultAsync();
        if (property is null || !ObjectId.TryParse(property.AgencyId, out var agencyObjectId))
        {
            return Array.Empty<PotentialProspectMatch>();
        }

        var contactFilter = Builders<Contact>.Filter.And(
            Builders<Contact>.Filter.Eq("agencyId", agencyObjectId),
            Builders<Contact>.Filter.AnyIn(c => c.Roles, new[]
            {
                ContactType.Buyer,
                ContactType.Investor,
                ContactType.Tenant
            }),
            Builders<Contact>.Filter.Ne(c => c.BuyerProfile, null));

        var contacts = await _contacts.Find(contactFilter).ToListAsync();
        var potentialProspects = contacts
            .Select(contact =>
            {
                var matchResult = PropertyMatchingService.Evaluate(property, contact);
                return new { Contact = contact, Match = matchResult };
            })
            .Where(x => x.Match.IsMatch)
            .OrderByDescending(x => x.Contact.HeatScore ?? 0)
            .ThenByDescending(x => x.Match.IsStrictMatch)
            .ThenBy(x => x.Contact.LastName)
            .ThenBy(x => x.Contact.FirstName)
            .Select(x => new PotentialProspectMatch
            {
                Contact = x.Contact,
                IsStrictMatch = x.Match.IsStrictMatch,
                Score = x.Match.Score,
                Warnings = x.Match.Warnings
            })
            .ToList();

        return potentialProspects;
    }

    public async Task<Property> CreateAsync(Property property)
    {
        await _demembrementCalculator.ApplyValuationAsync(property);

        if (string.IsNullOrWhiteSpace(property.Id))
        {
            property.Id = ObjectId.GenerateNewId().ToString();
        }

        if (string.IsNullOrWhiteSpace(property.PropertyCode) || !await IsPropertyCodeAvailableAsync(property.PropertyCode))
        {
            property.PropertyCode = await GeneratePropertyCodeAsync(property);
        }

        property.CreatedAt = DateTime.UtcNow;
        property.UpdatedAt = DateTime.UtcNow;
        await _properties.InsertOneAsync(property);

        await SyncPropertyLinksOnContactsAsync(
            propertyId: property.Id,
            previous: null,
            current: property);

        await RefreshProspectReadModelForPropertyAsync(property);

        return property;
    }

    public async Task<string> ReservePropertyCodeAsync(string agencyId, PropertyType propertyType, TransactionType transactionType)
    {
        var property = new Property
        {
            AgencyId = agencyId,
            PropertyType = propertyType,
            TransactionType = transactionType
        };

        return await GeneratePropertyCodeAsync(property);
    }

    public async Task<string> PreviewPropertyCodeAsync(string agencyId, PropertyType propertyType, TransactionType transactionType)
    {
        var property = new Property
        {
            AgencyId = agencyId,
            PropertyType = propertyType,
            TransactionType = transactionType
        };

        return await PeekPropertyCodeAsync(property);
    }

    private async Task<string> GeneratePropertyCodeAsync(Property property)
    {
        if (string.IsNullOrWhiteSpace(property.AgencyId))
        {
            throw new InvalidOperationException("AgencyId est obligatoire pour générer la référence du bien.");
        }

        var agency = await _agencies.Find(a => a.Id == property.AgencyId).FirstOrDefaultAsync();
        if (agency is null)
        {
            throw new InvalidOperationException($"Agence introuvable pour AgencyId '{property.AgencyId}'.");
        }

        var agencyCode = NormalizeAgencyCode(agency.Code);
        var propertyTypeCode = GetPropertyTypeCode(property.PropertyType);
        var transactionCode = GetTransactionTypeCode(property.TransactionType);
        var currentYear = DateTime.UtcNow.Year;
        var sequenceName = $"property:{agencyCode}:{currentYear}";

        // Protection complémentaire contre des collisions legacy (ancienne saisie manuelle).
        for (var attempt = 0; attempt < 5; attempt++)
        {
            var sequenceValue = await _sequenceService.GetNextSequenceAsync(sequenceName);
            var sequenceCode = sequenceValue.ToString("D4");
            var propertyCode = $"{agencyCode}-{propertyTypeCode}-{transactionCode}-{sequenceCode}";

            var alreadyExists = await _properties.Find(p => p.PropertyCode == propertyCode).AnyAsync();
            if (!alreadyExists)
            {
                return propertyCode;
            }

            _logger.LogWarning(
                "PropertyCode collision détectée pour {PropertyCode}. Tentative {Attempt}/5.",
                propertyCode,
                attempt + 1);
        }

        throw new InvalidOperationException("Impossible de générer une référence unique pour ce bien.");
    }

    private async Task<bool> IsPropertyCodeAvailableAsync(string propertyCode)
    {
        if (string.IsNullOrWhiteSpace(propertyCode))
        {
            return false;
        }

        return !await _properties.Find(p => p.PropertyCode == propertyCode).AnyAsync();
    }

    private async Task<string> PeekPropertyCodeAsync(Property property)
    {
        if (string.IsNullOrWhiteSpace(property.AgencyId))
        {
            throw new InvalidOperationException("AgencyId est obligatoire pour prévisualiser la référence du bien.");
        }

        var agency = await _agencies.Find(a => a.Id == property.AgencyId).FirstOrDefaultAsync();
        if (agency is null)
        {
            throw new InvalidOperationException($"Agence introuvable pour AgencyId '{property.AgencyId}'.");
        }

        var agencyCode = NormalizeAgencyCode(agency.Code);
        var propertyTypeCode = GetPropertyTypeCode(property.PropertyType);
        var transactionCode = GetTransactionTypeCode(property.TransactionType);
        var currentYear = DateTime.UtcNow.Year;
        var sequenceName = $"property:{agencyCode}:{currentYear}";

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
            var propertyCode = $"{agencyCode}-{propertyTypeCode}-{transactionCode}-{sequenceCode}";

            var alreadyExists = await _properties.Find(p => p.PropertyCode == propertyCode).AnyAsync();
            if (!alreadyExists)
            {
                return propertyCode;
            }
        }

        throw new InvalidOperationException("Impossible de prévisualiser une référence disponible pour ce bien.");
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

        return string.IsNullOrEmpty(normalized) ? "AGN" : normalized;
    }

    private static string GetPropertyTypeCode(PropertyType propertyType)
    {
        return propertyType switch
        {
            PropertyType.Apartment => "APT",
            PropertyType.House => "MAI",
            PropertyType.Land => "TER",
            PropertyType.Commercial => "COM",
            PropertyType.Parking => "PAR",
            PropertyType.Building => "IMM",
            PropertyType.Office => "BUR",
            PropertyType.Other => "AUT",
            _ => "AUT"
        };
    }

    private static string GetTransactionTypeCode(TransactionType transactionType)
    {
        return transactionType switch
        {
            TransactionType.Sale => "VEN",
            TransactionType.Rental => "LOC",
            TransactionType.LifeAnnuity => "VIA",
            TransactionType.BareOwnership => "NUE",
            TransactionType.UsufructSale => "USU",
            _ => "UNK"
        };
    }

    public async Task<bool> UpdateAsync(string id, Property property)
    {
        if (!ObjectId.TryParse(id, out _))
        {
            return false;
        }
        var existing = await _properties.Find(p => p.Id == id).FirstOrDefaultAsync();
        if (existing == null) return false;

        if (property.PropertyType != existing.PropertyType)
        {
            throw new InvalidOperationException(
                _localizationService.GetMessage(ValidationMessageKeys.PropertyTypeReadOnlyOnEdit));
        }

        if (property.TransactionType != existing.TransactionType)
        {
            throw new InvalidOperationException(
                _localizationService.GetMessage(ValidationMessageKeys.TransactionTypeReadOnlyOnEdit));
        }

        property.Id = existing.Id;
        property.CreatedAt = existing.CreatedAt;
        property.CreatedBy = existing.CreatedBy;
        property.PropertyType = existing.PropertyType;
        property.TransactionType = existing.TransactionType;
        property.PropertyCode = existing.PropertyCode;
        if (string.IsNullOrWhiteSpace(property.NegotiatorUserId))
        {
            property.NegotiatorUserId = existing.NegotiatorUserId;
        }

        await _demembrementCalculator.ApplyValuationAsync(property);
        property.UpdatedAt = DateTime.UtcNow;
        var result = await _properties.ReplaceOneAsync(p => p.Id == id, property);

        if (result.MatchedCount > 0)
        {
            await SyncPropertyLinksOnContactsAsync(
                propertyId: id,
                previous: existing,
                current: property);

            await RefreshProspectReadModelForPropertyAsync(property);
        }

        return result.MatchedCount > 0;
    }

    private static HashSet<string> ExtractLinkedContactIds(Property property)
    {
        var ids = new HashSet<string>(StringComparer.Ordinal);

        void AddIfValid(string? raw)
        {
            if (!string.IsNullOrWhiteSpace(raw))
            {
                var normalized = raw.Trim();
                if (ObjectId.TryParse(normalized, out _))
                {
                    ids.Add(normalized);
                }
            }
        }

        AddIfValid(property.OwnerContactId);
        AddIfValid(property.BuyerContact);
        AddIfValid(property.NotaryContactId);
        AddIfValid(property.SyndicContactId);
        AddIfValid(property.Owner); // legacy field

        return ids;
    }

    private async Task SyncPropertyLinksOnContactsAsync(
        string propertyId,
        Property? previous,
        Property current)
    {
        if (!ObjectId.TryParse(propertyId, out _))
        {
            return;
        }

        var oldContactIds = previous is null
            ? new HashSet<string>(StringComparer.Ordinal)
            : ExtractLinkedContactIds(previous);
        var newContactIds = ExtractLinkedContactIds(current);

        var toAdd = newContactIds.Except(oldContactIds, StringComparer.Ordinal).ToList();
        var toRemove = oldContactIds.Except(newContactIds, StringComparer.Ordinal).ToList();

        if (toAdd.Count > 0)
        {
            var addFilter = Builders<Contact>.Filter.In(c => c.Id, toAdd);
            var addUpdate = Builders<Contact>.Update
                .AddToSet(c => c.LinkedPropertyIds, propertyId)
                .Set(c => c.UpdatedAt, DateTime.UtcNow);
            await _contacts.UpdateManyAsync(addFilter, addUpdate);
        }

        if (toRemove.Count > 0)
        {
            var removeFilter = Builders<Contact>.Filter.In(c => c.Id, toRemove);
            var removeUpdate = Builders<Contact>.Update
                .Pull(c => c.LinkedPropertyIds, propertyId)
                .Set(c => c.UpdatedAt, DateTime.UtcNow);
            await _contacts.UpdateManyAsync(removeFilter, removeUpdate);
        }
    }

    public async Task<bool> DeleteAsync(string id)
    {
        if (!ObjectId.TryParse(id, out _))
        {
            return false;
        }

        await _propertyProspectCounter.RemovePropertyAsync(id);
        var result = await _properties.DeleteOneAsync(p => p.Id == id);
        return result.DeletedCount > 0;
    }

    public async Task<PagedResult<Property>> GetPagedAsync(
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
        bool compact = false)
    {
        var rawAgencyId = agencyId;
        agencyId = NormalizeAgencyId(agencyId);

        var selectedPropertyTypes = new List<PropertyType>();
        var normalizedAllowedAgencyIds = (allowedAgencyIds ?? Enumerable.Empty<string>())
            .Select(id => id?.Trim())
            .Where(id => !string.IsNullOrWhiteSpace(id) && ObjectId.TryParse(id, out _))
            .Distinct(StringComparer.Ordinal)
            .ToList();
        if (apartment) selectedPropertyTypes.Add(PropertyType.Apartment);
        if (house) selectedPropertyTypes.Add(PropertyType.House);
        if (land) selectedPropertyTypes.Add(PropertyType.Land);
        if (commercial) selectedPropertyTypes.Add(PropertyType.Commercial);
        if (parking) selectedPropertyTypes.Add(PropertyType.Parking);
        if (building) selectedPropertyTypes.Add(PropertyType.Building);
        if (office) selectedPropertyTypes.Add(PropertyType.Office);
        if (other) selectedPropertyTypes.Add(PropertyType.Other);

        _logger.LogInformation(
            "PropertyService.GetPagedAsync called | page={Page} pageSize={PageSize} search={Search} status={Status} transactionType={TransactionType} rawAgencyId={RawAgencyId} normalizedAgencyId={AgencyId} allowedAgencyCount={AllowedAgencyCount} propertyTypes={PropertyTypes}",
            page,
            pageSize,
            search,
            status,
            transactionType,
            rawAgencyId,
            agencyId,
            normalizedAllowedAgencyIds.Count,
            selectedPropertyTypes.Count == 0 ? "[]" : string.Join(",", selectedPropertyTypes));
        
        var filterBuilder = Builders<Property>.Filter;
        var filters = new List<FilterDefinition<Property>>();

        // Cloisonnement principal: limiter aux agences autorisées de l'utilisateur.
        if (normalizedAllowedAgencyIds.Count == 0)
        {
            filters.Add(filterBuilder.Where(_ => false));
        }

        // Filtre par agence si fourni
        if (!string.IsNullOrEmpty(agencyId))
        {
            if (!ObjectId.TryParse(agencyId, out var agencyObjectId))
            {
                _logger.LogWarning(
                    "PropertyService.GetPagedAsync invalid agencyId format | agencyId={AgencyId}",
                    agencyId);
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

        // Filtre par statut
        if (status.HasValue)
        {
            filters.Add(filterBuilder.Eq(p => p.Status, status.Value));
        }

        // Filtre par type de transaction
        if (transactionType.HasValue)
        {
            filters.Add(filterBuilder.Eq(p => p.TransactionType, transactionType.Value));
        }

        // Filtre multi-type de bien (flags envoyes par le frontend)
        if (selectedPropertyTypes.Count > 0)
        {
            filters.Add(filterBuilder.In(p => p.PropertyType, selectedPropertyTypes));

            _logger.LogInformation(
                "PropertyService.GetPagedAsync propertyType filter applied | selectedTypes={SelectedTypes}",
                string.Join(",", selectedPropertyTypes));
        }

        // Recherche textuelle
        if (!string.IsNullOrWhiteSpace(search))
        {
            var regex = new MongoDB.Bson.BsonRegularExpression(search, "i");
            filters.Add(filterBuilder.Or(
                filterBuilder.Regex(p => p.Title, regex),
                filterBuilder.Regex(p => p.Description, regex),
                filterBuilder.Regex(p => p.Address.City, regex),
                filterBuilder.Regex(p => p.Address.PostalCode, regex)
            ));
        }

        var filter = filters.Any() 
            ? filterBuilder.And(filters) 
            : filterBuilder.Empty;

        _logger.LogInformation(
            "PropertyService.GetPagedAsync filters built | appliedFilters={AppliedFilters} skip={Skip} limit={Limit}",
            filters.Count,
            (page - 1) * pageSize,
            pageSize);
        
        var totalCount = await _properties.CountDocumentsAsync(filter);
        
        var itemsQuery = _properties
            .Find(filter)
            .Sort(Builders<Property>.Sort.Descending(p => p.CreatedAt))
            .Skip((page - 1) * pageSize)
            .Limit(pageSize);

        List<Property> items;
        if (compact)
        {
            items = await itemsQuery
                .Project(p => new Property
                {
                    Id = p.Id,
                    PropertyCode = p.PropertyCode,
                    PropertyType = p.PropertyType,
                    TransactionType = p.TransactionType,
                    Status = p.Status,
                    Title = p.Title,
                    NetSellerPrice = p.NetSellerPrice,
                    MonthlyRent = p.MonthlyRent,
                    LivingArea = p.LivingArea,
                    LandArea = p.LandArea,
                    RoomsCount = p.RoomsCount,
                    BedroomsCount = p.BedroomsCount,
                    Address = p.Address == null
                        ? new Address()
                        : new Address
                        {
                            City = p.Address.City,
                            PostalCode = p.Address.PostalCode
                        },
                    Medias = p.Medias == null
                        ? new List<Media>()
                        : p.Medias.Select(m => new Media
                        {
                            Id = m.Id,
                            Url = m.Url,
                            Type = m.Type,
                            Description = m.Description
                        }).ToList(),
                    AgencyId = p.AgencyId,
                    CreatedAt = p.CreatedAt,
                    UpdatedAt = p.UpdatedAt
                })
                .ToListAsync();
        }
        else
        {
            items = await itemsQuery.ToListAsync();

            foreach (var item in items)
            {
                await _demembrementCalculator.ApplyValuationAsync(item);
            }
        }

        await _propertyProspectCounter.PopulatePotentialProspectsAsync(items);

        _logger.LogInformation(
            "PropertyService.GetPagedAsync result | returnedItems={ReturnedItems} totalCount={TotalCount} currentPage={Page}",
            items.Count,
            totalCount,
            page);

        return new PagedResult<Property>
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

    private async Task RefreshProspectReadModelForPropertyAsync(Property property)
    {
        try
        {
            await _propertyProspectCounter.InvalidatePropertyAsync(property);
        }
        catch (Exception ex)
        {
            _logger.LogWarning(
                ex,
                "Failed to refresh prospect read model for property {PropertyId}",
                property.Id);
        }
    }
}
