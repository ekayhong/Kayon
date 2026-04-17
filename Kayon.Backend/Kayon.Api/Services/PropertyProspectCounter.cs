using Kayon.Api.Models;
using MongoDB.Bson;
using MongoDB.Driver;

namespace Kayon.Api.Services;

public sealed class PropertyProspectCounter : IPropertyProspectCounter
{
    private readonly IMongoCollection<Contact> _contacts;
    private readonly IMongoCollection<Property> _properties;
    private readonly IMongoCollection<PropertyProspectReadModel> _readModels;
    private readonly ILogger<PropertyProspectCounter> _logger;

    public PropertyProspectCounter(
        IMongoDatabase database,
        ILogger<PropertyProspectCounter> logger)
    {
        _contacts = database.GetCollection<Contact>("contacts");
        _properties = database.GetCollection<Property>("properties");
        _readModels = database.GetCollection<PropertyProspectReadModel>("propertyProspectReadModels");
        _logger = logger;
    }

    public async Task PopulatePotentialProspectsAsync(IEnumerable<Property> properties)
    {
        var propertyList = properties as IList<Property> ?? properties.ToList();
        if (propertyList.Count == 0)
        {
            return;
        }

        var propertyIds = propertyList
            .Select(property => property.Id?.Trim())
            .Where(id => !string.IsNullOrWhiteSpace(id) && ObjectId.TryParse(id, out _))
            .Distinct(StringComparer.Ordinal)
            .ToList();

        Dictionary<string, PropertyProspectReadModel> readModelsByPropertyId;
        if (propertyIds.Count == 0)
        {
            readModelsByPropertyId = new Dictionary<string, PropertyProspectReadModel>(StringComparer.Ordinal);
        }
        else
        {
            var filter = Builders<PropertyProspectReadModel>.Filter.In(m => m.PropertyId, propertyIds);
            var readModels = await _readModels.Find(filter).ToListAsync();
            readModelsByPropertyId = readModels
                .GroupBy(model => model.PropertyId, StringComparer.Ordinal)
                .ToDictionary(
                    group => group.Key,
                    group => group.OrderByDescending(model => model.UpdatedAt).First(),
                    StringComparer.Ordinal);
        }

        var missingAgencyIds = propertyList
            .Where(property =>
                !string.IsNullOrWhiteSpace(property.Id) &&
                !readModelsByPropertyId.ContainsKey(property.Id.Trim()))
            .Select(property => NormalizeAgencyId(property.AgencyId))
            .Where(agencyId => agencyId is not null)
            .Distinct(StringComparer.Ordinal)
            .Cast<string>()
            .ToList();

        if (missingAgencyIds.Count > 0)
        {
            foreach (var agencyId in missingAgencyIds)
            {
                await InvalidateAgencyAsync(agencyId);
            }

            var refillFilter = Builders<PropertyProspectReadModel>.Filter.In(m => m.PropertyId, propertyIds);
            var refreshedReadModels = await _readModels.Find(refillFilter).ToListAsync();
            readModelsByPropertyId = refreshedReadModels
                .GroupBy(model => model.PropertyId, StringComparer.Ordinal)
                .ToDictionary(
                    group => group.Key,
                    group => group.OrderByDescending(model => model.UpdatedAt).First(),
                    StringComparer.Ordinal);
        }

        foreach (var property in propertyList)
        {
            var propertyId = property.Id?.Trim();
            if (string.IsNullOrWhiteSpace(propertyId) || !readModelsByPropertyId.TryGetValue(propertyId, out var readModel))
            {
                property.PotentialProspectsCount = 0;
                continue;
            }

            property.PotentialProspectsCount = readModel.PotentialProspectsCount;
        }
    }

    public async Task InvalidateAgencyAsync(string? agencyId)
    {
        var normalizedAgencyId = NormalizeAgencyId(agencyId);
        if (normalizedAgencyId is null)
        {
            return;
        }

        if (!ObjectId.TryParse(normalizedAgencyId, out var agencyObjectId))
        {
            return;
        }

        var propertyFilter = Builders<Property>.Filter.Eq("agencyId", agencyObjectId);
        var properties = await _properties.Find(propertyFilter).ToListAsync();

        if (properties.Count == 0)
        {
            var deleteFilter = Builders<PropertyProspectReadModel>.Filter.Eq(m => m.AgencyId, normalizedAgencyId);
            await _readModels.DeleteManyAsync(deleteFilter);
            return;
        }

        var contacts = await GetCandidateContactsAsync(agencyObjectId);
        var now = DateTime.UtcNow;
        var writeModels = new List<WriteModel<PropertyProspectReadModel>>();
        var activePropertyIds = new HashSet<string>(StringComparer.Ordinal);

        foreach (var property in properties)
        {
            if (!ObjectId.TryParse(property.Id, out _))
            {
                continue;
            }

            activePropertyIds.Add(property.Id);

            var count = PropertyMatchingService.CountPotentialMatches(property, contacts);
            var filter = Builders<PropertyProspectReadModel>.Filter.Eq(m => m.PropertyId, property.Id);
            var update = Builders<PropertyProspectReadModel>.Update
                .Set(m => m.AgencyId, normalizedAgencyId)
                .Set(m => m.PotentialProspectsCount, count)
                .Set(m => m.UpdatedAt, now);

            writeModels.Add(new UpdateOneModel<PropertyProspectReadModel>(filter, update)
            {
                IsUpsert = true
            });
        }

        if (writeModels.Count > 0)
        {
            await _readModels.BulkWriteAsync(writeModels, new BulkWriteOptions { IsOrdered = false });
        }

        var cleanupFilter = Builders<PropertyProspectReadModel>.Filter.And(
            Builders<PropertyProspectReadModel>.Filter.Eq(m => m.AgencyId, normalizedAgencyId),
            Builders<PropertyProspectReadModel>.Filter.Nin(m => m.PropertyId, activePropertyIds));
        await _readModels.DeleteManyAsync(cleanupFilter);

        _logger.LogDebug(
            "Recomputed prospect read model for agency {AgencyId} on {PropertyCount} properties",
            normalizedAgencyId,
            writeModels.Count);
    }

    public async Task InvalidatePropertyAsync(Property property)
    {
        if (!ObjectId.TryParse(property.Id, out _))
        {
            return;
        }

        var normalizedAgencyId = NormalizeAgencyId(property.AgencyId);
        if (normalizedAgencyId is null || !ObjectId.TryParse(normalizedAgencyId, out var agencyObjectId))
        {
            await RemovePropertyAsync(property.Id);
            return;
        }

        var contacts = await GetCandidateContactsAsync(agencyObjectId);
        var count = PropertyMatchingService.CountPotentialMatches(property, contacts);

        var filter = Builders<PropertyProspectReadModel>.Filter.Eq(m => m.PropertyId, property.Id);
        var update = Builders<PropertyProspectReadModel>.Update
            .Set(m => m.AgencyId, normalizedAgencyId)
            .Set(m => m.PotentialProspectsCount, count)
            .Set(m => m.UpdatedAt, DateTime.UtcNow);

        await _readModels.UpdateOneAsync(filter, update, new UpdateOptions { IsUpsert = true });
    }

    public async Task RemovePropertyAsync(string propertyId)
    {
        var normalizedPropertyId = propertyId?.Trim();
        if (string.IsNullOrWhiteSpace(normalizedPropertyId) || !ObjectId.TryParse(normalizedPropertyId, out _))
        {
            return;
        }

        await _readModels.DeleteOneAsync(m => m.PropertyId == normalizedPropertyId);
    }

    private async Task<IReadOnlyList<Contact>> GetCandidateContactsAsync(ObjectId agencyObjectId)
    {
        var contactFilter = Builders<Contact>.Filter.And(
            Builders<Contact>.Filter.Eq("agencyId", agencyObjectId),
            Builders<Contact>.Filter.AnyIn(c => c.Roles, new[]
            {
                ContactType.Buyer,
                ContactType.Investor,
                ContactType.Tenant
            }),
            Builders<Contact>.Filter.Ne(c => c.BuyerProfile, null));

        return await _contacts.Find(contactFilter).ToListAsync();
    }

    private static string? NormalizeAgencyId(string? agencyId)
    {
        var normalized = agencyId?.Trim();
        return string.IsNullOrEmpty(normalized) ? null : normalized;
    }
}