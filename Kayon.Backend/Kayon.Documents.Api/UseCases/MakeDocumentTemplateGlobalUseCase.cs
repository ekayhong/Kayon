using Kayon.Documents.Api.Repositories;

namespace Kayon.Documents.Api.UseCases;

public class MakeDocumentTemplateGlobalUseCase
{
    private readonly IDocumentTemplateRepository _repository;

    public MakeDocumentTemplateGlobalUseCase(IDocumentTemplateRepository repository)
    {
        _repository = repository;
    }

    public Task<bool> ExecuteAsync(string templateId, string agencyId)
    {
        return _repository.MakeGlobalAsync(templateId, agencyId);
    }
}
