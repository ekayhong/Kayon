using Kayon.Documents.Api.Models;
using Kayon.Documents.Api.Repositories;
using Kayon.Documents.Api.Services;

namespace Kayon.Documents.Api.UseCases;

/// <summary>
/// Use case pour mettre à jour le contenu HTML d'un template existant
/// </summary>
public class UpdateHtmlContentUseCase
{
    private readonly IDocumentTemplateRepository _repository;
    private readonly IBlobStorageService _blobStorageService;
    private readonly IHtmlValidationService _htmlValidationService;
    private readonly IHtmlTemplateService _htmlTemplateService;
    private readonly ILogger<UpdateHtmlContentUseCase> _logger;

    public UpdateHtmlContentUseCase(
        IDocumentTemplateRepository repository,
        IBlobStorageService blobStorageService,
        IHtmlValidationService htmlValidationService,
        IHtmlTemplateService htmlTemplateService,
        ILogger<UpdateHtmlContentUseCase> logger)
    {
        _repository = repository;
        _blobStorageService = blobStorageService;
        _htmlValidationService = htmlValidationService;
        _htmlTemplateService = htmlTemplateService;
        _logger = logger;
    }

    /// <summary>
    /// Met à jour le contenu HTML d'un template existant
    /// </summary>
    /// <param name="templateId">ID du template à mettre à jour</param>
    /// <param name="agencyId">ID de l'agence (pour vérification des droits)</param>
    /// <param name="htmlFileStream">Nouveau fichier HTML</param>
    /// <param name="fileName">Nom du fichier</param>
    /// <param name="updatedBy">ID de l'utilisateur effectuant la mise à jour</param>
    /// <returns>Template mis à jour</returns>
    public async Task<DocumentTemplate?> ExecuteAsync(
        string templateId,
        string? agencyId,
        Stream htmlFileStream,
        string fileName,
        string? _updatedBy,
        bool globalOnly = false)
    {
        try
        {
            // Récupérer le template existant
            DocumentTemplate? template;

            if (globalOnly)
            {
                template = await _repository.GetByIdAsync(
                    templateId,
                    null,
                    activeOnly: true,
                    includeGlobal: false);

                if (template != null && !template.IsGlobal)
                {
                    template = null;
                }
            }
            else
            {
                if (string.IsNullOrWhiteSpace(agencyId))
                {
                    return null;
                }

                template = await _repository.GetByIdAsync(
                    templateId,
                    agencyId,
                    activeOnly: true,
                    includeGlobal: false);
            }

            if (template == null)
            {
                _logger.LogWarning(
                    "Template not found. TemplateId: {TemplateId}",
                    templateId);
                return null;
            }

            // Lire et valider le nouveau contenu HTML
            using var reader = new StreamReader(htmlFileStream, leaveOpen: true);
            var htmlContent = await reader.ReadToEndAsync();
            htmlFileStream.Position = 0;

            var validationResult = await _htmlValidationService.ValidateHtmlTemplateAsync(htmlContent);
            if (!validationResult.IsValid)
            {
                var errors = string.Join(", ", validationResult.Errors);
                throw new InvalidOperationException($"HTML validation failed: {errors}");
            }

            // Extraire les nouvelles variables du template
            var detectedVariables = _htmlTemplateService.ExtractVariablesFromTemplate(htmlContent);

            // Supprimer l'ancien fichier HTML du stockage
            if (!string.IsNullOrEmpty(template.HtmlUrl))
            {
                try
                {
                    await _blobStorageService.DeleteHtmlTemplateAsync(template.HtmlUrl);
                }
                catch (Exception ex)
                {
                    _logger.LogWarning(ex, 
                        "Failed to delete old HTML file: {HtmlUrl}", 
                        template.HtmlUrl);
                    // Continue même si la suppression échoue
                }
            }

            // Uploader le nouveau fichier HTML
            var uniqueFileName = $"{Guid.NewGuid()}_{fileName}";
            var storageScope = !string.IsNullOrWhiteSpace(agencyId)
                ? agencyId
                : (!string.IsNullOrWhiteSpace(template.AgencyId) ? template.AgencyId : "global");

            var newHtmlUrl = await _blobStorageService.UploadHtmlTemplateAsync(
                storageScope,
                uniqueFileName,
                htmlFileStream);

            // Mettre à jour le template
            template.HtmlUrl = newHtmlUrl;
            template.FileSize = htmlContent.Length;
            template.Variables = detectedVariables.Select(v => new TemplateVariable
            {
                Name = v,
                Type = "string",
                Description = $"Variable: {v}",
                Required = true
            }).ToList();
            template.UpdatedAt = DateTime.UtcNow;
            template.Version++;

            var updated = await _repository.ReplaceAsync(templateId, template);
            if (!updated)
            {
                _logger.LogWarning(
                    "Failed to persist HTML update for template {TemplateId}",
                    templateId);
                return null;
            }

            _logger.LogInformation(
                "HTML template content updated successfully. TemplateId: {TemplateId}, NewVersion: {Version}",
                template.Id,
                template.Version);

            return template;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, 
                "Failed to update HTML content for template {TemplateId}", 
                templateId);
            throw;
        }
    }
}
