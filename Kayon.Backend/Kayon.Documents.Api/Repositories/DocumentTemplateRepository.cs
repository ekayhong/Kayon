using Kayon.Documents.Api.Models;
using MongoDB.Driver;

namespace Kayon.Documents.Api.Repositories;

public class DocumentTemplateRepository : IDocumentTemplateRepository
{
    private readonly IMongoCollection<DocumentTemplate> _templatesCollection;

    public DocumentTemplateRepository(IMongoDatabase database)
    {
        _templatesCollection = database.GetCollection<DocumentTemplate>("document_templates");
        EnsureIndexes();
    }

    private void EnsureIndexes()
    {
        var globalAgencyIndex = new CreateIndexModel<DocumentTemplate>(
            Builders<DocumentTemplate>.IndexKeys
                .Ascending(x => x.IsGlobal)
                .Ascending(x => x.AgencyId));

        _templatesCollection.Indexes.CreateOne(globalAgencyIndex);
    }

    public async Task<DocumentTemplate?> GetByIdAsync(
        string id,
        string? agencyId = null,
        bool activeOnly = true,
        bool includeGlobal = false)
    {
        var filter = Builders<DocumentTemplate>.Filter.Eq(t => t.Id, id);

        if (!string.IsNullOrWhiteSpace(agencyId))
        {
            if (includeGlobal)
            {
                var agencyOrGlobal = Builders<DocumentTemplate>.Filter.Or(
                    Builders<DocumentTemplate>.Filter.Eq(t => t.IsGlobal, true),
                    Builders<DocumentTemplate>.Filter.Eq(t => t.AgencyId, agencyId));

                filter &= agencyOrGlobal;
            }
            else
            {
                filter &= Builders<DocumentTemplate>.Filter.Eq(t => t.AgencyId, agencyId);
            }
        }

        if (activeOnly)
        {
            filter &= Builders<DocumentTemplate>.Filter.Eq(t => t.IsActive, true);
        }

        return await _templatesCollection.Find(filter).FirstOrDefaultAsync();
    }

    public async Task<List<DocumentTemplate>> GetByAgencyAsync(
        string agencyId,
        bool activeOnly = true,
        bool includeGlobal = true)
    {
        FilterDefinition<DocumentTemplate> filter;

        if (includeGlobal)
        {
            filter = Builders<DocumentTemplate>.Filter.Or(
                Builders<DocumentTemplate>.Filter.Eq(t => t.IsGlobal, true),
                Builders<DocumentTemplate>.Filter.Eq(t => t.AgencyId, agencyId));
        }
        else
        {
            filter = Builders<DocumentTemplate>.Filter.Eq(t => t.AgencyId, agencyId);
        }

        if (activeOnly)
        {
            filter &= Builders<DocumentTemplate>.Filter.Eq(t => t.IsActive, true);
        }

        return await _templatesCollection
            .Find(filter)
            .SortByDescending(t => t.CreatedAt)
            .ToListAsync();
    }

    public async Task<List<DocumentTemplate>> GetAllAsync(bool activeOnly = false)
    {
        var filter = activeOnly
            ? Builders<DocumentTemplate>.Filter.Eq(t => t.IsActive, true)
            : Builders<DocumentTemplate>.Filter.Empty;

        return await _templatesCollection
            .Find(filter)
            .SortByDescending(t => t.CreatedAt)
            .ToListAsync();
    }

    public async Task<DocumentTemplate> CreateAsync(DocumentTemplate template)
    {
        template.NormalizeAndValidateScope();

        await _templatesCollection.InsertOneAsync(template);
        return template;
    }

    public async Task<bool> ReplaceAsync(string id, DocumentTemplate template)
    {
        template.Id = id;
        template.NormalizeAndValidateScope();
        var result = await _templatesCollection.ReplaceOneAsync(
            t => t.Id == id,
            template);
        return result.ModifiedCount > 0;
    }

    public async Task<bool> SoftDeleteAsync(string id, string? agencyId = null, bool globalOnly = false)
    {
        var filter = Builders<DocumentTemplate>.Filter.Eq(t => t.Id, id);

        if (globalOnly)
        {
            // Superadmin : uniquement les templates globaux
            filter &= Builders<DocumentTemplate>.Filter.Eq(t => t.IsGlobal, true);
        }
        else if (!string.IsNullOrWhiteSpace(agencyId))
        {
            // Agence : uniquement ses propres templates
            filter &= Builders<DocumentTemplate>.Filter.Eq(t => t.AgencyId, agencyId);
        }

        var update = Builders<DocumentTemplate>.Update
            .Set(t => t.IsActive, false)
            .Set(t => t.UpdatedAt, DateTime.UtcNow);

        var result = await _templatesCollection.UpdateOneAsync(filter, update);
        return result.ModifiedCount > 0;
    }

    public async Task<bool> MakeGlobalAsync(string templateId, string currentAgencyId)
    {
        var filter = Builders<DocumentTemplate>.Filter.And(
            Builders<DocumentTemplate>.Filter.Eq(x => x.Id, templateId),
            Builders<DocumentTemplate>.Filter.Eq(x => x.AgencyId, currentAgencyId),
            Builders<DocumentTemplate>.Filter.Eq(x => x.IsGlobal, false));

        var update = Builders<DocumentTemplate>.Update
            .Set(x => x.IsGlobal, true)
            .Set(x => x.AgencyId, null)
            .Set(x => x.UpdatedAt, DateTime.UtcNow);

        var result = await _templatesCollection.UpdateOneAsync(filter, update);
        return result.ModifiedCount > 0;
    }

    public async Task<long> MakeManyGlobalAsync(string agencyId, DocumentTemplateCategory? category = null)
    {
        var filterBuilder = Builders<DocumentTemplate>.Filter;
        var filter = filterBuilder.And(
            filterBuilder.Eq(x => x.AgencyId, agencyId),
            filterBuilder.Eq(x => x.IsGlobal, false));

        if (category.HasValue)
        {
            filter &= filterBuilder.Eq(x => x.Category, category.Value);
        }

        var update = Builders<DocumentTemplate>.Update
            .Set(x => x.IsGlobal, true)
            .Set(x => x.AgencyId, null)
            .Set(x => x.UpdatedAt, DateTime.UtcNow);

        var result = await _templatesCollection.UpdateManyAsync(filter, update);
        return result.ModifiedCount;
    }
}
