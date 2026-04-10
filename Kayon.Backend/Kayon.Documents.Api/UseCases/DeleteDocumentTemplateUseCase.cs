using Kayon.Documents.Api.Repositories;

namespace Kayon.Documents.Api.UseCases;

public class DeleteDocumentTemplateUseCase
{
    private readonly IDocumentTemplateRepository _repository;

    public DeleteDocumentTemplateUseCase(IDocumentTemplateRepository repository)
    {
        _repository = repository;
    }

    /// <summary>
    /// Supprime un template.
    /// Si globalOnly=true, seuls les templates globaux (IsGlobal=true, AgencyId=null) peuvent être supprimés.
    /// Sinon, seuls les templates appartenant à agencyId peuvent être supprimés.
    /// </summary>
    public Task<bool> ExecuteAsync(string templateId, string? agencyId, bool globalOnly = false)
    {
        return _repository.SoftDeleteAsync(templateId, agencyId, globalOnly);
    }
}
