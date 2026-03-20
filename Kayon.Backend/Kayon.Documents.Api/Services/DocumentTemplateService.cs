using Kayon.Documents.Api.Configurations;
using Kayon.Documents.Api.Models;
using Microsoft.Extensions.Options;
using MongoDB.Driver;

namespace Kayon.Documents.Api.Services;

/// <summary>
/// Service pour gérer les modèles de documents (templates)
/// Responsabilités: CRUD templates, stockage MongoDB
/// </summary>
public interface IDocumentTemplateService
{
    /// <summary>
    /// Upload un template HTML et crée l'entité MongoDB
    /// </summary>
    Task<DocumentTemplate> UploadHtmlTemplateAsync(
        string agencyId,
        string name,
        string? description,
        string type,
        Stream htmlFileStream,
        string fileName);

    /// <summary>
    /// Crée un nouveau template
    /// </summary>
    Task<DocumentTemplate> CreateTemplateAsync(DocumentTemplate template);

    /// <summary>
    /// Récupère un template par ID
    /// </summary>
    Task<DocumentTemplate?> GetTemplateByIdAsync(string id);

    /// <summary>
    /// Liste tous les templates d'une agence
    /// </summary>
    Task<List<DocumentTemplate>> GetTemplatesByAgencyAsync(string agencyId, bool activeOnly = true);

    /// <summary>
    /// Met à jour un template
    /// </summary>
    Task<bool> UpdateTemplateAsync(string id, DocumentTemplate template);

    /// <summary>
    /// Supprime un template
    /// </summary>
    Task<bool> DeleteTemplateAsync(string id);
}

/// <summary>
/// Implémentation du service DocumentTemplate
/// Utilise MongoDB pour la persistance
/// </summary>
public class DocumentTemplateService : IDocumentTemplateService
{
    private readonly IMongoDatabase _database;
    private readonly IMongoCollection<DocumentTemplate> _templatesCollection;
    private readonly IBlobStorageService _blobStorageService;
    private readonly IHtmlValidationService _htmlValidationService;
    private readonly IHtmlTemplateService _htmlTemplateService;
    private readonly ILogger<DocumentTemplateService> _logger;

    public DocumentTemplateService(
        IMongoDatabase database,
        IBlobStorageService blobStorageService,
        IHtmlValidationService htmlValidationService,
        IHtmlTemplateService htmlTemplateService,
        ILogger<DocumentTemplateService> logger)
    {
        _database = database;
        _templatesCollection = database.GetCollection<DocumentTemplate>("document_templates");
        _blobStorageService = blobStorageService;
        _htmlValidationService = htmlValidationService;
        _htmlTemplateService = htmlTemplateService;
        _logger = logger;
    }

    /// <summary>
    /// Upload template HTML complet: validation, extraction variables, stockage blob, création MongoDB
    /// </summary>
    public async Task<DocumentTemplate> UploadHtmlTemplateAsync(
        string agencyId,
        string name,
        string? description,
        string type,
        Stream htmlFileStream,
        string fileName)
    {
        try
        {
            // Lire le contenu HTML
            using var reader = new StreamReader(htmlFileStream, leaveOpen: true);
            var htmlContent = await reader.ReadToEndAsync();
            htmlFileStream.Position = 0; // Reset pour upload

            // Validation HTML
            var validationResult = await _htmlValidationService.ValidateHtmlTemplateAsync(htmlContent);
            if (!validationResult.IsValid)
            {
                var errors = string.Join(", ", validationResult.Errors);
                throw new InvalidOperationException($"HTML validation failed: {errors}");
            }

            // Extraction automatique des variables
            var detectedVariables = _htmlTemplateService.ExtractVariablesFromTemplate(htmlContent);

            // Upload vers Blob Storage
            var uniqueFileName = $"{Guid.NewGuid()}_{fileName}";
            var htmlUrl = await _blobStorageService.UploadHtmlTemplateAsync(agencyId, uniqueFileName, htmlFileStream);

            // Créer l'entité template
            var template = new DocumentTemplate
            {
                AgencyId = agencyId,
                Name = name,
                Description = description,
                Type = type,
                HtmlUrl = htmlUrl,
                FileSize = htmlContent.Length,
                Variables = detectedVariables.Select(v => new TemplateVariable
                {
                    Name = v,
                    Type = "string",
                    Description = $"Variable: {v}",
                    Required = true
                }).ToList(),
                CreatedAt = DateTime.UtcNow,
                UpdatedAt = DateTime.UtcNow,
                IsActive = true,
                Version = 1
            };

            await _templatesCollection.InsertOneAsync(template);

            _logger.LogInformation(
                "HTML template uploaded successfully. TemplateId: {TemplateId}, AgencyId: {AgencyId}, Variables: {Variables}",
                template.Id,
                agencyId,
                string.Join(", ", detectedVariables));

            return template;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to upload HTML template for agency {AgencyId}", agencyId);
            throw;
        }
    }

    /// <summary>
    /// Crée un nouveau template dans MongoDB
    /// </summary>
    public async Task<DocumentTemplate> CreateTemplateAsync(DocumentTemplate template)
    {
        try
        {
            template.CreatedAt = DateTime.UtcNow;
            template.UpdatedAt = DateTime.UtcNow;
            
            await _templatesCollection.InsertOneAsync(template);
            
            _logger.LogInformation(
                "Template created: {TemplateId} for agency {AgencyId}",
                template.Id,
                template.AgencyId);
            
            return template;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error creating template for agency {AgencyId}", template.AgencyId);
            throw;
        }
    }

    /// <summary>
    /// Récupère un template par son ID
    /// </summary>
    public async Task<DocumentTemplate?> GetTemplateByIdAsync(string id)
    {
        try
        {
            return await _templatesCollection
                .Find(t => t.Id == id && t.IsActive)
                .FirstOrDefaultAsync();
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error retrieving template {TemplateId}", id);
            throw;
        }
    }

    /// <summary>
    /// Liste les templates d'une agence
    /// </summary>
    public async Task<List<DocumentTemplate>> GetTemplatesByAgencyAsync(string agencyId, bool activeOnly = true)
    {
        try
        {
            var filter = Builders<DocumentTemplate>.Filter.Eq(t => t.AgencyId, agencyId);
            
            if (activeOnly)
                filter &= Builders<DocumentTemplate>.Filter.Eq(t => t.IsActive, true);

            var templates = await _templatesCollection
                .Find(filter)
                .SortByDescending(t => t.CreatedAt)
                .ToListAsync();

            return templates;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error retrieving templates for agency {AgencyId}", agencyId);
            throw;
        }
    }

    /// <summary>
    /// Met à jour un template existant
    /// </summary>
    public async Task<bool> UpdateTemplateAsync(string id, DocumentTemplate template)
    {
        try
        {
            template.UpdatedAt = DateTime.UtcNow;
            template.Version++;

            var result = await _templatesCollection.ReplaceOneAsync(
                t => t.Id == id,
                template);

            if (result.ModifiedCount > 0)
            {
                _logger.LogInformation("Template updated: {TemplateId}", id);
            }

            return result.ModifiedCount > 0;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error updating template {TemplateId}", id);
            throw;
        }
    }

    /// <summary>
    /// Supprime (soft delete) un template
    /// </summary>
    public async Task<bool> DeleteTemplateAsync(string id)
    {
        try
        {
            var update = Builders<DocumentTemplate>.Update.Set(t => t.IsActive, false);
            
            var result = await _templatesCollection.UpdateOneAsync(
                t => t.Id == id,
                update);

            if (result.ModifiedCount > 0)
            {
                _logger.LogInformation("Template deleted: {TemplateId}", id);
            }

            return result.ModifiedCount > 0;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error deleting template {TemplateId}", id);
            throw;
        }
    }
}
