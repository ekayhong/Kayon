using Kayon.Documents.Api.Models;
using Kayon.Documents.Api.Repositories;

namespace Kayon.Documents.Api.UseCases;

public class ListDocumentTemplatesUseCase
{
    private readonly IDocumentTemplateRepository _repository;

    public ListDocumentTemplatesUseCase(IDocumentTemplateRepository repository)
    {
        _repository = repository;
    }

    public Task<List<DocumentTemplate>> ExecuteAsync(
        string? agencyId,
        bool activeOnly = true)
    {
        if (string.IsNullOrEmpty(agencyId))
            return _repository.GetAllAsync(activeOnly);

        return _repository.GetByAgencyAsync(agencyId, activeOnly, includeGlobal: true);
    }
}
