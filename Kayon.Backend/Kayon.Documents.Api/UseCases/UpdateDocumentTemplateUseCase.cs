using Kayon.Documents.Api.DTOs;
using Kayon.Documents.Api.Models;
using Kayon.Documents.Api.Repositories;

namespace Kayon.Documents.Api.UseCases;

public class UpdateDocumentTemplateUseCase
{
    private readonly IDocumentTemplateRepository _repository;

    public UpdateDocumentTemplateUseCase(IDocumentTemplateRepository repository)
    {
        _repository = repository;
    }

    public async Task<DocumentTemplate?> ExecuteAsync(
        string templateId,
        string agencyId,
        UpdateTemplateRequest request)
    {
        var existing = await _repository.GetByIdAsync(
            templateId,
            agencyId,
            activeOnly: false);

        if (existing == null)
        {
            return null;
        }

        existing.Name = request.Name.Trim();
        existing.Description = string.IsNullOrWhiteSpace(request.Description)
            ? null
            : request.Description.Trim();
        existing.Type = request.Type.Trim();
        existing.Category = request.Category;
        existing.UpdatedAt = DateTime.UtcNow;
        existing.Version += 1;

        var updated = await _repository.ReplaceAsync(templateId, existing);
        return updated ? existing : null;
    }
}
