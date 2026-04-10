using System.Diagnostics;
using System.Text.Json;
using Kayon.Documents.Api.Configurations;
using Kayon.Documents.Api.DTOs;
using Kayon.Documents.Api.Models;
using Kayon.Documents.Api.Repositories;
using Microsoft.Extensions.Options;
using MongoDB.Bson;
using MongoDB.Driver;

namespace Kayon.Documents.Api.Services;

/// <summary>
/// Service pour gérer les documents générés
/// Responsabilités: créer, lister, récupérer les documents générés
/// </summary>
public interface IDocumentGenerationService
{
    /// <summary>
    /// Génère un document PDF à partir d'un template et de données
    /// </summary>
    Task<GeneratedDocument> GenerateDocumentAsync(
        string templateId,
        Dictionary<string, object?> data,
        string agencyId,
        string? propertyId = null,
        string? ownerId = null,
        string? generatedBy = null,
        string? outputFileName = null);

    /// <summary>
    /// Récupère un document généré par ID
    /// </summary>
    Task<GeneratedDocument?> GetGeneratedDocumentAsync(string id);

    /// <summary>
    /// Liste les documents générés d'une agence
    /// </summary>
    Task<List<GeneratedDocument>> GetGeneratedDocumentsByAgencyAsync(string agencyId);

    /// <summary>
    /// Incrémente le compteur de téléchargement
    /// </summary>
    Task UpdateDownloadCountAsync(string documentId);
}

/// <summary>
/// Implémentation du service de génération de documents
/// Orchestre HTML Template -> Scriban -> DinkToPdf
/// </summary>
public class DocumentGenerationService : IDocumentGenerationService
{
    private readonly IDocumentTemplateRepository _templateRepository;
    private readonly IHtmlTemplateService _htmlTemplateService;
    private readonly IPdfConverterService _pdfConverterService;
    private readonly IBlobStorageService _blobStorageService;
    private readonly IFileStorageService _fileStorageService;
    private readonly ILogger<DocumentGenerationService> _logger;
    private readonly MongoDB.Driver.IMongoCollection<GeneratedDocument> _generatedDocsCollection;
    private readonly IMongoCollection<BsonDocument> _agenciesCollection;
    private readonly IMongoCollection<BsonDocument> _usersCollection;

    public DocumentGenerationService(
        IDocumentTemplateRepository templateRepository,
        IHtmlTemplateService htmlTemplateService,
        IPdfConverterService pdfConverterService,
        IBlobStorageService blobStorageService,
        IFileStorageService fileStorageService,
        MongoDB.Driver.IMongoDatabase database,
        ILogger<DocumentGenerationService> logger)
    {
        _templateRepository = templateRepository;
        _htmlTemplateService = htmlTemplateService;
        _pdfConverterService = pdfConverterService;
        _blobStorageService = blobStorageService;
        _fileStorageService = fileStorageService;
        _logger = logger;
        _generatedDocsCollection = database.GetCollection<GeneratedDocument>("generated_documents");
        _agenciesCollection = database.GetCollection<BsonDocument>("agencies");
        _usersCollection = database.GetCollection<BsonDocument>("users");
    }

    /// <summary>
    /// Génère un document complet: HTML Template -> Scriban Render -> PDF
    /// Workflow: 
    /// 1. Récupère template HTML depuis Blob Storage
    /// 2. Rend le template avec Scriban (applique données)
    /// 3. Convertit HTML rendu en PDF avec DinkToPdf
    /// 4. Stocke fichier PDF
    /// 5. Crée enregistrement MongoDB
    /// </summary>
    public async Task<GeneratedDocument> GenerateDocumentAsync(
        string templateId,
        Dictionary<string, object?> data,
        string agencyId,
        string? propertyId = null,
        string? ownerId = null,
        string? generatedBy = null,
        string? outputFileName = null)
    {
        var normalizedData = NormalizeData(data);
        var generatedDoc = new GeneratedDocument
        {
            TemplateId = templateId,
            AgencyId = agencyId,
            PropertyId = propertyId,
            OwnerId = ownerId,
            GeneratedBy = generatedBy,
            DataSnapshot = JsonSerializer.Serialize(normalizedData),
            Status = "processing"
        };

        try
        {
            // 1. Récupère template depuis MongoDB
            var template = await _templateRepository.GetByIdAsync(
                templateId,
                agencyId,
                activeOnly: true,
                includeGlobal: true);
            if (template == null)
            {
                throw new FileNotFoundException($"Template {templateId} not found");
            }

            _logger.LogInformation(
                "Starting document generation from template {TemplateId} for agency {AgencyId}",
                templateId,
                agencyId);

            // 2. Télécharge le HTML depuis Blob Storage
            var htmlTemplate = await _blobStorageService.DownloadHtmlTemplateAsync(template.HtmlUrl);

            _logger.LogInformation("HTML template downloaded from blob: {HtmlUrl}", template.HtmlUrl);

            // 2.1 LOG DÉTAILLÉ DU PAYLOAD
            _logger.LogInformation(
                "=== PAYLOAD DEBUG === TemplateId: {TemplateId}, AgencyId: {AgencyId}",
                templateId,
                agencyId);
            
            _logger.LogInformation("Full payload JSON: {Payload}", JsonSerializer.Serialize(normalizedData, new JsonSerializerOptions { WriteIndented = true }));
            
            // Log spécifique pour property.medias
            if (normalizedData.TryGetValue("property", out var propertyObj) && propertyObj is Dictionary<string, object> property)
            {
                _logger.LogInformation("Property keys: {Keys}", string.Join(", ", property.Keys));
                
                if (property.TryGetValue("medias", out var mediasObj))
                {
                    _logger.LogInformation("Medias type: {Type}", mediasObj?.GetType().FullName ?? "null");
                    _logger.LogInformation("Medias value: {Value}", JsonSerializer.Serialize(mediasObj));
                    
                    if (mediasObj is IEnumerable<object> mediasList)
                    {
                        var count = mediasList.Count();
                        _logger.LogInformation("Medias count: {Count}", count);
                        
                        foreach (var (media, index) in mediasList.Select((m, i) => (m, i)))
                        {
                            _logger.LogInformation("Media[{Index}]: {Media}", index, JsonSerializer.Serialize(media));
                        }
                    }
                }
                else
                {
                    _logger.LogWarning("property.medias NOT FOUND in payload!");
                }
            }
            else
            {
                _logger.LogWarning("property NOT FOUND in payload!");
            }

            // 2.2 Enrichit les scopes agency/agent si absents (compat clients anciens)
            await EnrichTemplateScopesFromDatabaseAsync(normalizedData, agencyId, generatedBy);

            // 2.2 Assure les scopes top-level requis par le template
            var detectedVariables = _htmlTemplateService.ExtractVariablesFromTemplate(htmlTemplate);
            var autoInjectedScopes = EnsureTemplateScopes(normalizedData, detectedVariables);
            if (autoInjectedScopes.Count > 0)
            {
                _logger.LogWarning(
                    "Template payload missing/invalid scopes; auto-injected defaults for: {Scopes}. TemplateId: {TemplateId}, AgencyId: {AgencyId}",
                    string.Join(", ", autoInjectedScopes),
                    templateId,
                    agencyId);
            }

            // 3. Rend le template avec Scriban (remplace {{variables}})
            var renderedHtml = await _htmlTemplateService.RenderTemplateAsync(htmlTemplate, normalizedData);

            _logger.LogInformation(
                "Template rendered with Scriban. Data keys: {Keys}",
                string.Join(", ", normalizedData.Keys));
            
            // Log du HTML rendu (premiers 2000 caractères pour voir si les URLs sont présentes)
            var htmlPreview = renderedHtml.Length > 2000 ? renderedHtml.Substring(0, 2000) : renderedHtml;
            _logger.LogInformation("Rendered HTML preview (first 2000 chars): {Html}", htmlPreview);

            // 4. Convertit HTML en PDF avec DinkToPdf
            var pdfOptions = new PdfOptions
            {
                PageSize = "A4",
                Orientation = "Portrait",
                MarginTop = 10,
                MarginBottom = 10,
                MarginLeft = 10,
                MarginRight = 10
            };

            var pdfBytes = await _pdfConverterService.ConvertHtmlToPdfAsync(renderedHtml, pdfOptions);

            _logger.LogInformation("Converted HTML to PDF. Size: {Size} bytes", pdfBytes.Length);

            // 5. Stocke PDF dans File Storage
            var pdfFileName = GeneratePdfFileName(
                template,
                outputFileName,
                normalizedData,
                propertyId);
            var tempPdfPath = Path.Combine(Path.GetTempPath(), $"{Guid.NewGuid()}.pdf");

            try
            {
                await File.WriteAllBytesAsync(tempPdfPath, pdfBytes);

                var storedFileUrl = await _fileStorageService.SaveFileAsync(
                    tempPdfPath,
                    $"documents/{agencyId}/{pdfFileName}");

                // 6. Crée enregistrement MongoDB
                generatedDoc.Name = pdfFileName;
                generatedDoc.FileUrl = storedFileUrl;
                generatedDoc.FileSize = pdfBytes.Length;
                generatedDoc.Status = "success";
                generatedDoc.GeneratedAt = DateTime.UtcNow;

                await _generatedDocsCollection.InsertOneAsync(generatedDoc);

                _logger.LogInformation(
                    "Document generated successfully: {DocumentId}, fileSize: {Size}",
                    generatedDoc.Id,
                    generatedDoc.FileSize);

                return generatedDoc;
            }
            finally
            {
                // Nettoyage du fichier temporaire
                if (File.Exists(tempPdfPath))
                {
                    try
                    {
                        File.Delete(tempPdfPath);
                    }
                    catch (Exception ex)
                    {
                        _logger.LogWarning(ex, "Failed to delete temp file: {Path}", tempPdfPath);
                    }
                }
            }
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error generating document from template {TemplateId}", templateId);

            generatedDoc.Status = "failed";
            generatedDoc.ErrorMessage = ex.Message;
            generatedDoc.GeneratedAt = DateTime.UtcNow;

            await _generatedDocsCollection.InsertOneAsync(generatedDoc);

            throw;
        }
    }

    /// <summary>
    /// Récupère un document généré
    /// </summary>
    public async Task<GeneratedDocument?> GetGeneratedDocumentAsync(string id)
    {
        try
        {
            return await _generatedDocsCollection
                .Find(d => d.Id == id)
                .FirstOrDefaultAsync();
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error retrieving generated document {DocumentId}", id);
            throw;
        }
    }

    /// <summary>
    /// Liste les documents générés par une agence
    /// </summary>
    public async Task<List<GeneratedDocument>> GetGeneratedDocumentsByAgencyAsync(string agencyId)
    {
        try
        {
            var documents = await _generatedDocsCollection
                .Find(d => d.AgencyId == agencyId && d.Status == "success")
                .SortByDescending(d => d.GeneratedAt)
                .ToListAsync();

            return documents;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error retrieving generated documents for agency {AgencyId}", agencyId);
            throw;
        }
    }

    /// <summary>
    /// Met à jour le compteur de téléchargement
    /// </summary>
    public async Task UpdateDownloadCountAsync(string documentId)
    {
        try
        {
            var update = MongoDB.Driver.Builders<GeneratedDocument>.Update
                .Inc(d => d.DownloadCount, 1)
                .Set(d => d.LastAccessedAt, DateTime.UtcNow);

            await _generatedDocsCollection.UpdateOneAsync(
                d => d.Id == documentId,
                update);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error updating download count for document {DocumentId}", documentId);
        }
    }

    private static Dictionary<string, object> NormalizeData(
        Dictionary<string, object?> data)
    {
        var normalized = new Dictionary<string, object>();
        foreach (var (key, value) in data)
        {
            normalized[key] = NormalizeValue(value);
        }

        EnsurePropertyCollections(normalized);
        return normalized;
    }

    private static void EnsurePropertyCollections(Dictionary<string, object> data)
    {
        if (!data.TryGetValue("property", out var propertyValue))
        {
            return;
        }

        if (propertyValue is not Dictionary<string, object> property)
        {
            return;
        }

        if (!property.TryGetValue("medias", out var mediasValue) || mediasValue is null)
        {
            property["medias"] = new List<object>();
            return;
        }

        if (mediasValue is string text && string.IsNullOrWhiteSpace(text))
        {
            property["medias"] = new List<object>();
        }
    }

    private static object NormalizeValue(object? value)
    {
        if (value is JsonElement element)
        {
            return NormalizeJsonElement(element);
        }

        if (value is IDictionary<string, object?> dict)
        {
            var normalized = new Dictionary<string, object>();
            foreach (var (key, nested) in dict)
            {
                normalized[key] = NormalizeValue(nested);
            }
            return normalized;
        }

        if (value is IEnumerable<object?> list && value is not string)
        {
            return list.Select(NormalizeValue).ToList();
        }

        return value ?? string.Empty;
    }

    private async Task EnrichTemplateScopesFromDatabaseAsync(
        Dictionary<string, object> data,
        string agencyId,
        string? generatedBy)
    {
        Dictionary<string, object>? agencyScope = null;
        if (data.TryGetValue("agency", out var existingAgencyValue) && existingAgencyValue is Dictionary<string, object> existingAgencyScope)
        {
            agencyScope = existingAgencyScope;
        }

        if (IsMissingScope(data, "agency"))
        {
            var agency = await _agenciesCollection
                .Find(BuildIdFilter(agencyId))
                .FirstOrDefaultAsync();

            if (agency != null)
            {
                var addressText = string.Empty;
                if (agency.TryGetValue("address", out var addressValue) && addressValue.IsBsonDocument)
                {
                    addressText = FormatAddress(addressValue.AsBsonDocument);
                }

                var rawLogo = GetString(agency, "logo", "logoUrl");
                var rawLogoUrl = GetString(agency, "logoUrl", "logo");
                var normalizedLogo = NormalizeLogoUrlForPdf(rawLogo, data);
                var normalizedLogoUrl = NormalizeLogoUrlForPdf(rawLogoUrl, data);

                // Si le logo est vide, utiliser un logo par défaut
                const string defaultLogo = "https://via.placeholder.com/200x80/0066CC/FFFFFF?text=LOGO";
                if (string.IsNullOrWhiteSpace(normalizedLogo))
                {
                    normalizedLogo = defaultLogo;
                }
                if (string.IsNullOrWhiteSpace(normalizedLogoUrl))
                {
                    normalizedLogoUrl = defaultLogo;
                }

                agencyScope = new Dictionary<string, object>
                {
                    ["name"] = GetString(agency, "legalName", "name"),
                    ["logo"] = normalizedLogo,
                    ["logoUrl"] = normalizedLogoUrl,
                    ["email"] = GetString(agency, "email"),
                    ["phone"] = GetString(agency, "phone"),
                    ["address"] = addressText,
                    ["website"] = GetString(agency, "website"),
                    ["siret"] = GetString(agency, "businessId", "siret")
                };

                _logger.LogInformation(
                    "Agency scope auto-filled. AgencyId={AgencyId}, Logo: raw={RawLogo}, normalized={NormalizedLogo}, LogoUrl: raw={RawLogoUrl}, normalized={NormalizedLogoUrl}, UsedDefault={UsedDefault}", 
                    agencyId, rawLogo, normalizedLogo, rawLogoUrl, normalizedLogoUrl, 
                    string.IsNullOrWhiteSpace(rawLogo) && string.IsNullOrWhiteSpace(rawLogoUrl));
            }
        }

        if (agencyScope != null)
        {
            var currentLogo = GetString(agencyScope, "logo", "logoUrl");
            var currentLogoUrl = GetString(agencyScope, "logoUrl", "logo");

            if (string.IsNullOrWhiteSpace(currentLogo) || string.IsNullOrWhiteSpace(currentLogoUrl))
            {
                var agency = await _agenciesCollection
                    .Find(BuildIdFilter(agencyId))
                    .FirstOrDefaultAsync();

                if (agency != null)
                {
                    var addressText = string.Empty;
                    if (agency.TryGetValue("address", out var addressValue) && addressValue.IsBsonDocument)
                    {
                        addressText = FormatAddress(addressValue.AsBsonDocument);
                    }

                    var rawLogo = GetString(agency, "logo", "logoUrl");
                    var rawLogoUrl = GetString(agency, "logoUrl", "logo");
                    var normalizedLogo = NormalizeLogoUrlForPdf(rawLogo, data);
                    var normalizedLogoUrl = NormalizeLogoUrlForPdf(rawLogoUrl, data);

                    const string defaultLogo = "https://via.placeholder.com/200x80/0066CC/FFFFFF?text=LOGO";
                    if (string.IsNullOrWhiteSpace(normalizedLogo))
                    {
                        normalizedLogo = defaultLogo;
                    }
                    if (string.IsNullOrWhiteSpace(normalizedLogoUrl))
                    {
                        normalizedLogoUrl = defaultLogo;
                    }

                    agencyScope["name"] = GetString(agency, "legalName", "name");
                    agencyScope["logo"] = normalizedLogo;
                    agencyScope["logoUrl"] = normalizedLogoUrl;
                    agencyScope["email"] = GetString(agency, "email");
                    agencyScope["phone"] = GetString(agency, "phone");
                    agencyScope["address"] = addressText;
                    agencyScope["website"] = GetString(agency, "website");
                    agencyScope["siret"] = GetString(agency, "businessId", "siret");

                    _logger.LogInformation(
                        "Agency scope logo alias ensured. AgencyId={AgencyId}, Logo={Logo}, LogoUrl={LogoUrl}",
                        agencyId,
                        normalizedLogo,
                        normalizedLogoUrl);
                }
            }
        }

        if (agencyScope != null)
        {
            data["agency"] = agencyScope;
        }

        if (IsMissingScope(data, "agent") && !string.IsNullOrWhiteSpace(generatedBy))
        {
            var user = await _usersCollection
                .Find(BuildIdFilter(generatedBy!))
                .FirstOrDefaultAsync();

            if (user != null)
            {
                var firstName = GetString(user, "firstName");
                var lastName = GetString(user, "lastName");
                var fullName = string.Join(" ", new[] { firstName, lastName }
                    .Where(v => !string.IsNullOrWhiteSpace(v))).Trim();

                data["agent"] = new Dictionary<string, object>
                {
                    ["firstName"] = firstName,
                    ["lastName"] = lastName,
                    ["fullName"] = fullName,
                    ["email"] = GetString(user, "email"),
                    ["phone"] = GetString(user, "phoneNumber", "phone")
                };

                _logger.LogInformation("Agent scope auto-filled from users collection for UserId {UserId}", generatedBy);
            }
        }
    }

    private static FilterDefinition<BsonDocument> BuildIdFilter(string id)
    {
        if (ObjectId.TryParse(id, out var objectId))
        {
            return Builders<BsonDocument>.Filter.Eq("_id", objectId);
        }

        return Builders<BsonDocument>.Filter.Eq("_id", id);
    }

    private static bool IsMissingScope(Dictionary<string, object> data, string scope)
    {
        if (!data.TryGetValue(scope, out var value) || value is null)
        {
            return true;
        }

        if (value is string text)
        {
            return string.IsNullOrWhiteSpace(text);
        }

        if (value is Dictionary<string, object> dictionary)
        {
            return dictionary.Count == 0;
        }

        return false;
    }

    private static string GetString(BsonDocument doc, params string[] keys)
    {
        foreach (var key in keys)
        {
            if (!doc.TryGetValue(key, out var value) || value.IsBsonNull)
            {
                continue;
            }

            var text = value.ToString();
            if (!string.IsNullOrWhiteSpace(text))
            {
                return text;
            }
        }

        return string.Empty;
    }

    private static string GetString(Dictionary<string, object> dict, params string[] keys)
    {
        foreach (var key in keys)
        {
            if (!dict.TryGetValue(key, out var value) || value is null)
            {
                continue;
            }

            var text = value.ToString();
            if (!string.IsNullOrWhiteSpace(text))
            {
                return text;
            }
        }

        return string.Empty;
    }

    private static string FormatAddress(BsonDocument address)
    {
        var parts = new[]
        {
            GetString(address, "streetNumber"),
            GetString(address, "streetType"),
            GetString(address, "street"),
            GetString(address, "postalCode", "zipCode"),
            GetString(address, "city"),
            GetString(address, "country")
        };

        return string.Join(", ", parts.Where(p => !string.IsNullOrWhiteSpace(p)));
    }

    private static string NormalizeLogoUrlForPdf(string rawLogoUrl, Dictionary<string, object> data)
    {
        if (string.IsNullOrWhiteSpace(rawLogoUrl))
        {
            return string.Empty;
        }

        var trimmed = rawLogoUrl.Trim();
        var mediaBaseUri = TryGetPropertyMediaBaseUri(data);

        if (Uri.TryCreate(trimmed, UriKind.Absolute, out var logoUri))
        {
            if (mediaBaseUri != null && IsLocalHost(logoUri.Host))
            {
                return BuildAbsoluteUrl(mediaBaseUri, logoUri.AbsolutePath);
            }

            return trimmed;
        }

        if (mediaBaseUri != null)
        {
            return BuildAbsoluteUrl(mediaBaseUri, trimmed);
        }

        return trimmed;
    }

    private static Uri? TryGetPropertyMediaBaseUri(Dictionary<string, object> data)
    {
        if (!data.TryGetValue("property", out var propertyValue) || propertyValue is not Dictionary<string, object> property)
        {
            return null;
        }

        if (!property.TryGetValue("medias", out var mediasValue) || mediasValue is not IEnumerable<object> medias)
        {
            return null;
        }

        foreach (var media in medias)
        {
            if (media is not Dictionary<string, object> mediaDict)
            {
                continue;
            }

            if (!mediaDict.TryGetValue("url", out var urlObj) || urlObj is not string url || string.IsNullOrWhiteSpace(url))
            {
                continue;
            }

            if (!Uri.TryCreate(url, UriKind.Absolute, out var uri))
            {
                continue;
            }

            return new Uri($"{uri.Scheme}://{uri.Authority}");
        }

        return null;
    }

    private static bool IsLocalHost(string host)
    {
        return host.Equals("localhost", StringComparison.OrdinalIgnoreCase)
            || host.Equals("127.0.0.1")
            || host.Equals("::1");
    }

    private static string BuildAbsoluteUrl(Uri baseUri, string pathOrUrl)
    {
        if (string.IsNullOrWhiteSpace(pathOrUrl))
        {
            return string.Empty;
        }

        var sanitizedPath = pathOrUrl.Trim();
        if (sanitizedPath.StartsWith("http://", StringComparison.OrdinalIgnoreCase)
            || sanitizedPath.StartsWith("https://", StringComparison.OrdinalIgnoreCase))
        {
            return sanitizedPath;
        }

        if (!sanitizedPath.StartsWith('/'))
        {
            sanitizedPath = "/" + sanitizedPath;
        }

        return $"{baseUri.Scheme}://{baseUri.Authority}{sanitizedPath}";
    }

    private static List<string> EnsureTemplateScopes(
        Dictionary<string, object> data,
        IEnumerable<string> templateVariables)
    {
        var injectedScopes = new List<string>();

        var requiredScopes = templateVariables
            .Select(GetRootScope)
            .Where(scope => !string.IsNullOrWhiteSpace(scope))
            .Distinct(StringComparer.OrdinalIgnoreCase)
            .ToList();

        foreach (var scope in requiredScopes)
        {
            if (EnsureScopeObject(data, scope!, CreateDefaultScope(scope!)))
            {
                injectedScopes.Add(scope!);
            }
        }

        return injectedScopes;
    }

    private static string? GetRootScope(string variable)
    {
        if (string.IsNullOrWhiteSpace(variable))
        {
            return null;
        }

        var dotIndex = variable.IndexOf('.');
        if (dotIndex <= 0)
        {
            return null;
        }

        return variable[..dotIndex].Trim();
    }

    private static Dictionary<string, object> CreateDefaultScope(string scope)
    {
        if (scope.Equals("agency", StringComparison.OrdinalIgnoreCase))
        {
            return new Dictionary<string, object>
            {
                ["name"] = string.Empty,
                ["logo"] = string.Empty,
                ["email"] = string.Empty,
                ["phone"] = string.Empty,
                ["address"] = string.Empty,
                ["website"] = string.Empty,
                ["siret"] = string.Empty
            };
        }

        return new Dictionary<string, object>();
    }

    private static bool EnsureScopeObject(
        Dictionary<string, object> data,
        string key,
        Dictionary<string, object> defaultValue)
    {
        if (!data.TryGetValue(key, out var value) || value is null)
        {
            data[key] = defaultValue;
            return true;
        }

        if (value is string text && string.IsNullOrWhiteSpace(text))
        {
            data[key] = defaultValue;
            return true;
        }

        return false;
    }

    private static object NormalizeJsonElement(JsonElement element)
    {
        return element.ValueKind switch
        {
            JsonValueKind.Object => element.EnumerateObject()
                .ToDictionary(p => p.Name, p => NormalizeJsonElement(p.Value)),
            JsonValueKind.Array => element.EnumerateArray()
                .Select(NormalizeJsonElement)
                .ToList(),
            JsonValueKind.String => element.GetString() ?? string.Empty,
            JsonValueKind.Number => element.TryGetInt64(out var l)
                ? l
                : element.GetDouble(),
            JsonValueKind.True => true,
            JsonValueKind.False => false,
            _ => string.Empty,
        };
    }

    /// <summary>
    /// Génère un nom de fichier PDF selon la convention:
    /// codeProperty_nomDocument.pdf
    /// Avec fallback si le code property est absent.
    /// </summary>
    private string GeneratePdfFileName(
        DocumentTemplate template,
        string? customName,
        Dictionary<string, object> data,
        string? propertyId)
    {
        var documentNameRaw = !string.IsNullOrWhiteSpace(customName)
            ? customName
            : template.Name;

        var codePropertyRaw = ExtractPropertyCode(data);
        if (string.IsNullOrWhiteSpace(codePropertyRaw))
        {
            codePropertyRaw = propertyId;
        }

        var safeCodeProperty = SanitizeFileNamePart(codePropertyRaw, "property");
        var safeDocumentName = SanitizeFileNamePart(documentNameRaw, "document");

        return $"{safeCodeProperty}_{safeDocumentName}.pdf";
    }

    private static string? ExtractPropertyCode(Dictionary<string, object> data)
    {
        if (!data.TryGetValue("property", out var propertyValue) ||
            propertyValue is not Dictionary<string, object> property)
        {
            return null;
        }

        if (property.TryGetValue("commercialId", out var commercialId))
        {
            var value = commercialId?.ToString();
            if (!string.IsNullOrWhiteSpace(value))
            {
                return value;
            }
        }

        if (property.TryGetValue("codeProperty", out var codeProperty))
        {
            var value = codeProperty?.ToString();
            if (!string.IsNullOrWhiteSpace(value))
            {
                return value;
            }
        }

        if (property.TryGetValue("reference", out var reference))
        {
            var value = reference?.ToString();
            if (!string.IsNullOrWhiteSpace(value))
            {
                return value;
            }
        }

        return null;
    }

    private static string SanitizeFileNamePart(string? rawValue, string fallback)
    {
        if (string.IsNullOrWhiteSpace(rawValue))
        {
            return fallback;
        }

        var withoutPdfExtension = rawValue.EndsWith(".pdf", StringComparison.OrdinalIgnoreCase)
            ? rawValue[..^4]
            : rawValue;

        var cleaned = System.Text.RegularExpressions.Regex.Replace(
            withoutPdfExtension,
            @"[^A-Za-z0-9_-]+",
            "_");

        cleaned = cleaned.Trim('_');
        return string.IsNullOrWhiteSpace(cleaned) ? fallback : cleaned;
    }
}
