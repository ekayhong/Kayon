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
        string? agencyId,
        UpdateTemplateRequest request,
        bool globalOnly = false)
    {
        DocumentTemplate? existing;

        if (globalOnly)
        {
            existing = await _repository.GetByIdAsync(
                templateId,
                null,
                activeOnly: true,
                includeGlobal: false);

            if (existing != null && !existing.IsGlobal)
            {
                existing = null;
            }
        }
        else
        {
            if (string.IsNullOrWhiteSpace(agencyId))
            {
                return null;
            }

            existing = await _repository.GetByIdAsync(
                templateId,
                agencyId,
                activeOnly: true,
                includeGlobal: false);
        }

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
        existing.PropertyType = request.PropertyType;
        existing.TransactionType = request.TransactionType;
        existing.NormalizeAndValidateApplicability();
        existing.UpdatedAt = DateTime.UtcNow;
        existing.Version += 1;

        var updated = await _repository.ReplaceAsync(templateId, existing);
        return updated ? existing : null;
    }
}
