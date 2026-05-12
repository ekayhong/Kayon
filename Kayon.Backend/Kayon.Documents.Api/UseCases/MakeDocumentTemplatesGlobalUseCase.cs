using Kayon.Documents.Api.Models;
using Kayon.Documents.Api.Repositories;

namespace Kayon.Documents.Api.UseCases;

public class MakeDocumentTemplatesGlobalUseCase
{
    private readonly IDocumentTemplateRepository _repository;

    public MakeDocumentTemplatesGlobalUseCase(IDocumentTemplateRepository repository)
    {
        _repository = repository;
    }

    public Task<long> ExecuteAsync(string agencyId, DocumentTemplateCategory? category = null)
    {
        return _repository.MakeManyGlobalAsync(agencyId, category);
    }
}
