using Kayon.Documents.Api.Models;

namespace Kayon.Documents.Api.Repositories;

public interface IDocumentTemplateRepository
{
    Task<DocumentTemplate?> GetByIdAsync(
        string id,
        string? agencyId = null,
        bool activeOnly = true,
        bool includeGlobal = false);

    Task<List<DocumentTemplate>> GetByAgencyAsync(
        string agencyId,
        bool activeOnly = true,
        bool includeGlobal = true);

    Task<List<DocumentTemplate>> GetAllAsync(bool activeOnly = false);

    Task<DocumentTemplate> CreateAsync(DocumentTemplate template);

    Task<bool> ReplaceAsync(string id, DocumentTemplate template);

    Task<bool> SoftDeleteAsync(string id, string? agencyId = null, bool globalOnly = false);

    Task<bool> MakeGlobalAsync(string templateId, string currentAgencyId);

    Task<long> MakeManyGlobalAsync(string agencyId, DocumentTemplateCategory? category = null);
}
