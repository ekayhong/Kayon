using Kayon.Documents.Api.Models;
using Kayon.Documents.Api.Repositories;

namespace Kayon.Documents.Api.UseCases;

public class GetDocumentTemplateUseCase
{
    private readonly IDocumentTemplateRepository _repository;

    public GetDocumentTemplateUseCase(IDocumentTemplateRepository repository)
    {
        _repository = repository;
    }

    public Task<DocumentTemplate?> ExecuteAsync(
        string templateId,
        string? agencyId = null,
        bool activeOnly = true)
    {
        return _repository.GetByIdAsync(
            templateId,
            agencyId,
            activeOnly,
            includeGlobal: true);
    }
}
