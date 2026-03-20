using System.Text;
using Kayon.Documents.Api.Models;
using MongoDB.Driver;

namespace Kayon.Documents.Api.Services;

public interface IDefaultGlobalTemplateSeeder
{
    Task EnsureSeededAsync(CancellationToken cancellationToken = default);
}

public class DefaultGlobalTemplateSeeder : IDefaultGlobalTemplateSeeder
{
    private const string TemplateName = "Affiche vitrine (Paysage)";
    private const string TemplateType = "Affiche";
    private const string TemplateFileName = "affiche-vitrine-vente-paysage-moderne.html";
    private const string DefaultAgencyStorageKey = "global";

    private readonly IMongoCollection<DocumentTemplate> _templatesCollection;
    private readonly IBlobStorageService _blobStorageService;
    private readonly IHtmlValidationService _htmlValidationService;
    private readonly IHtmlTemplateService _htmlTemplateService;
    private readonly IWebHostEnvironment _environment;
    private readonly ILogger<DefaultGlobalTemplateSeeder> _logger;

    public DefaultGlobalTemplateSeeder(
        IMongoDatabase database,
        IBlobStorageService blobStorageService,
        IHtmlValidationService htmlValidationService,
        IHtmlTemplateService htmlTemplateService,
        IWebHostEnvironment environment,
        ILogger<DefaultGlobalTemplateSeeder> logger)
    {
        _templatesCollection = database.GetCollection<DocumentTemplate>("document_templates");
        _blobStorageService = blobStorageService;
        _htmlValidationService = htmlValidationService;
        _htmlTemplateService = htmlTemplateService;
        _environment = environment;
        _logger = logger;
    }

    public async Task EnsureSeededAsync(CancellationToken cancellationToken = default)
    {
        // Cherche un template global existant avec ce nom
        var globalFilter = Builders<DocumentTemplate>.Filter.And(
            Builders<DocumentTemplate>.Filter.Eq(x => x.IsGlobal, true),
            Builders<DocumentTemplate>.Filter.Eq(x => x.Name, TemplateName),
            Builders<DocumentTemplate>.Filter.Eq(x => x.Category, DocumentTemplateCategory.Transaction));

        var existing = await _templatesCollection.Find(globalFilter).FirstOrDefaultAsync(cancellationToken);

        if (existing != null)
        {
            if (!existing.IsActive)
            {
                await _templatesCollection.UpdateOneAsync(globalFilter,
                    Builders<DocumentTemplate>.Update.Set(x => x.IsActive, true).Set(x => x.UpdatedAt, DateTime.UtcNow),
                    cancellationToken: cancellationToken);
                _logger.LogInformation("Default global template re-activated: {TemplateName}", TemplateName);
            }
            return;
        }

        // Migre un template non-global existant avec ce nom vers global
        var anyFilter = Builders<DocumentTemplate>.Filter.And(
            Builders<DocumentTemplate>.Filter.Eq(x => x.Name, TemplateName),
            Builders<DocumentTemplate>.Filter.Eq(x => x.Category, DocumentTemplateCategory.Transaction));

        var nonGlobal = await _templatesCollection.Find(anyFilter).FirstOrDefaultAsync(cancellationToken);
        if (nonGlobal != null)
        {
            await _templatesCollection.UpdateOneAsync(anyFilter,
                Builders<DocumentTemplate>.Update
                    .Set(x => x.IsGlobal, true)
                    .Set(x => x.AgencyId, (string?)null)
                    .Set(x => x.IsActive, true)
                    .Set(x => x.UpdatedAt, DateTime.UtcNow),
                cancellationToken: cancellationToken);
            _logger.LogInformation("Existing template promoted to global: {TemplateName}", TemplateName);
            return;
        }

        var templatePath = Path.Combine(_environment.ContentRootPath, "Templates", TemplateFileName);
        if (!File.Exists(templatePath))
        {
            _logger.LogWarning("Default global template file not found: {TemplatePath}", templatePath);
            return;
        }

        var htmlContent = await File.ReadAllTextAsync(templatePath, cancellationToken);
        var validation = await _htmlValidationService.ValidateHtmlTemplateAsync(htmlContent);
        if (!validation.IsValid)
        {
            _logger.LogWarning(
                "Default global template is invalid and will not be seeded: {Errors}",
                string.Join(" | ", validation.Errors));
            return;
        }

        await using var stream = new MemoryStream(Encoding.UTF8.GetBytes(htmlContent));
        var htmlUrl = await _blobStorageService.UploadHtmlTemplateAsync(
            DefaultAgencyStorageKey,
            TemplateFileName,
            stream);

        var variables = _htmlTemplateService.ExtractVariablesFromTemplate(htmlContent);
        var now = DateTime.UtcNow;

        var template = new DocumentTemplate
        {
            AgencyId = null,
            IsGlobal = true,
            Name = TemplateName,
            Description = "Template global par defaut - affiche vitrine paysage transaction",
            Type = TemplateType,
            Category = DocumentTemplateCategory.Transaction,
            HtmlUrl = htmlUrl,
            FileSize = htmlContent.Length,
            Variables = variables.Select(v => new TemplateVariable
            {
                Name = v,
                Type = "string",
                Description = $"Variable: {v}",
                Required = true
            }).ToList(),
            CreatedAt = now,
            UpdatedAt = now,
            IsActive = true,
            Version = 1
        };

        await _templatesCollection.InsertOneAsync(template, cancellationToken: cancellationToken);
        _logger.LogInformation("Default global template seeded: {TemplateName}", TemplateName);
    }
}