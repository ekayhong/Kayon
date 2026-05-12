using Kayon.Documents.Api.Models;
using Kayon.Documents.Api.Repositories;
using Kayon.Documents.Api.Services;

namespace Kayon.Documents.Api.UseCases;

public class UploadHtmlTemplateUseCase
{
    private readonly IDocumentTemplateRepository _repository;
    private readonly IBlobStorageService _blobStorageService;
    private readonly IHtmlValidationService _htmlValidationService;
    private readonly IHtmlTemplateService _htmlTemplateService;
    private readonly ILogger<UploadHtmlTemplateUseCase> _logger;

    public UploadHtmlTemplateUseCase(
        IDocumentTemplateRepository repository,
        IBlobStorageService blobStorageService,
        IHtmlValidationService htmlValidationService,
        IHtmlTemplateService htmlTemplateService,
        ILogger<UploadHtmlTemplateUseCase> logger)
    {
        _repository = repository;
        _blobStorageService = blobStorageService;
        _htmlValidationService = htmlValidationService;
        _htmlTemplateService = htmlTemplateService;
        _logger = logger;
    }

    public async Task<DocumentTemplate> ExecuteAsync(
        string? agencyId,
        string name,
        string? description,
        string type,
        DocumentTemplateCategory category,
        string? propertyType,
        string? transactionType,
        Stream htmlFileStream,
        string fileName,
        string? createdBy,
        bool isGlobal = false)
    {
        try
        {
            using var reader = new StreamReader(htmlFileStream, leaveOpen: true);
            var htmlContent = await reader.ReadToEndAsync();
            htmlFileStream.Position = 0;

            var validationResult = await _htmlValidationService.ValidateHtmlTemplateAsync(htmlContent);
            if (!validationResult.IsValid)
            {
                var errors = string.Join(", ", validationResult.Errors);
                throw new InvalidOperationException($"HTML validation failed: {errors}");
            }

            var detectedVariables = _htmlTemplateService.ExtractVariablesFromTemplate(htmlContent);

            var storageKey = isGlobal ? "global" : agencyId!;
            var uniqueFileName = $"{Guid.NewGuid()}_{fileName}";
            var htmlUrl = await _blobStorageService.UploadHtmlTemplateAsync(
                storageKey,
                uniqueFileName,
                htmlFileStream);

            var template = new DocumentTemplate
            {
                AgencyId = isGlobal ? null : agencyId,
                IsGlobal = isGlobal,
                Name = name.Trim(),
                Description = string.IsNullOrWhiteSpace(description)
                    ? null
                    : description.Trim(),
                Type = type.Trim(),
                Category = category,
                PropertyType = propertyType,
                TransactionType = transactionType,
                HtmlUrl = htmlUrl,
                FileSize = htmlContent.Length,
                Variables = detectedVariables.Select(v => new TemplateVariable
                {
                    Name = v,
                    Type = "string",
                    Description = $"Variable: {v}",
                    Required = true
                }).ToList(),
                CreatedBy = createdBy,
                CreatedAt = DateTime.UtcNow,
                UpdatedAt = DateTime.UtcNow,
                IsActive = true,
                Version = 1
            };

            template.NormalizeAndValidateApplicability();

            await _repository.CreateAsync(template);

            _logger.LogInformation(
                "HTML template uploaded successfully. TemplateId: {TemplateId}, AgencyId: {AgencyId}",
                template.Id,
                agencyId);

            return template;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to upload HTML template for agency {AgencyId}", agencyId);
            throw;
        }
    }
}
