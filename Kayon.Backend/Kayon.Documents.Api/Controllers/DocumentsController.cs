using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Authorization;
using Microsoft.Extensions.Options;
using System.Security.Cryptography;
using System.Security.Claims;
using System.Text;
using Kayon.Documents.Api.Configurations;
using Kayon.Documents.Api.DTOs;
using Kayon.Documents.Api.Models;
using Kayon.Documents.Api.Services;
using Kayon.Documents.Api.UseCases;

namespace Kayon.Documents.Api.Controllers;

/// <summary>
/// Contrôleur pour la gestion des documents
/// Routes: /api/documents
/// Authentification: JWT Bearer (Authorize)
/// </summary>
[ApiController]
[Route("api/[controller]")]
[Authorize]
public class DocumentsController : ControllerBase
{
    private readonly ListDocumentTemplatesUseCase _listTemplatesUseCase;
    private readonly GetDocumentTemplateUseCase _getTemplateUseCase;
    private readonly UploadHtmlTemplateUseCase _uploadTemplateUseCase;
    private readonly UpdateDocumentTemplateUseCase _updateTemplateUseCase;
    private readonly UpdateHtmlContentUseCase _updateHtmlContentUseCase;
    private readonly DeleteDocumentTemplateUseCase _deleteTemplateUseCase;
    private readonly MakeDocumentTemplateGlobalUseCase _makeTemplateGlobalUseCase;
    private readonly MakeDocumentTemplatesGlobalUseCase _makeTemplatesGlobalUseCase;
    private readonly IDocumentGenerationService _generationService;
    private readonly IFileStorageService _fileStorageService;
    private readonly StorageSettings _storageSettings;
    private readonly ILogger<DocumentsController> _logger;

    public DocumentsController(
        ListDocumentTemplatesUseCase listTemplatesUseCase,
        GetDocumentTemplateUseCase getTemplateUseCase,
        UploadHtmlTemplateUseCase uploadTemplateUseCase,
        UpdateDocumentTemplateUseCase updateTemplateUseCase,
        UpdateHtmlContentUseCase updateHtmlContentUseCase,
        DeleteDocumentTemplateUseCase deleteTemplateUseCase,
        MakeDocumentTemplateGlobalUseCase makeTemplateGlobalUseCase,
        MakeDocumentTemplatesGlobalUseCase makeTemplatesGlobalUseCase,
        IDocumentGenerationService generationService,
        IFileStorageService fileStorageService,
        IOptions<StorageSettings> storageSettings,
        ILogger<DocumentsController> logger)
    {
        _listTemplatesUseCase = listTemplatesUseCase;
        _getTemplateUseCase = getTemplateUseCase;
        _uploadTemplateUseCase = uploadTemplateUseCase;
        _updateTemplateUseCase = updateTemplateUseCase;
        _updateHtmlContentUseCase = updateHtmlContentUseCase;
        _deleteTemplateUseCase = deleteTemplateUseCase;
        _makeTemplateGlobalUseCase = makeTemplateGlobalUseCase;
        _makeTemplatesGlobalUseCase = makeTemplatesGlobalUseCase;
        _generationService = generationService;
        _fileStorageService = fileStorageService;
        _storageSettings = storageSettings.Value;
        _logger = logger;
    }

    /// <summary>
    /// Liste les templates.
    /// Superadmin : tous les templates, avec filtres optionnels agencyId et globalOnly.
    /// Administrator avec agencyId : ses propres templates + globaux.
    /// Administrator sans agencyId : TOUS les templates globaux.
    /// Agence : ses propres templates + globaux uniquement.
    /// GET /api/documents/templates?agencyId=xxx&amp;globalOnly=true
    /// </summary>
    [HttpGet("templates")]
    public async Task<ActionResult<ApiResponse<List<DocumentTemplateDto>>>> GetTemplates(
        [FromQuery] string? agencyId = null,
        [FromQuery] bool? globalOnly = null)
    {
        try
        {
            var allowedAgencyIds = GetAllowedAgencyIdsFromClaims();
            var role = GetUserRole();
            var isSuperAdmin = IsRole(role, "superadmin");
            var isAdministrator = IsRole(role, "administrator");

            List<DocumentTemplate> templates;

            if (isSuperAdmin)
            {
                // Superadmin : tous les templates, puis filtre côté app si demandé
                templates = await _listTemplatesUseCase.ExecuteAsync(agencyId, activeOnly: true);
                if (globalOnly == true)
                    templates = templates.Where(t => t.IsGlobal).ToList();
            }
            else if (allowedAgencyIds.Count > 0)
            {
                templates = await LoadTemplatesForAllowedAgenciesAsync(allowedAgencyIds);

                if (globalOnly == true)
                    templates = templates.Where(t => t.IsGlobal).ToList();
            }
            else if (isAdministrator)
            {
                // Administrator sans aucune agence rattachée : templates globaux seulement
                templates = await _listTemplatesUseCase.ExecuteAsync(null, activeOnly: true);
                templates = templates.Where(t => t.IsGlobal).ToList();

                if (globalOnly == true)
                    templates = templates.Where(t => t.IsGlobal).ToList();
            }
            else
            {
                if (allowedAgencyIds.Count == 0)
                    return StatusCode(403, new ApiResponse<List<DocumentTemplateDto>>
                    {
                        Success = false,
                        Message = "No active agency association found for this user. Please log out and log back in."
                    });

                templates = await LoadTemplatesForAllowedAgenciesAsync(allowedAgencyIds);
                if (globalOnly == true)
                    templates = templates.Where(t => t.IsGlobal).ToList();
            }

            var dtos = templates.Select(MapToDto).ToList();
            return Ok(new ApiResponse<List<DocumentTemplateDto>>
            {
                Success = true,
                Message = "Templates retrieved successfully",
                Data = dtos
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error retrieving templates");
            return StatusCode(500, new ApiResponse<List<DocumentTemplateDto>>
            {
                Success = false,
                Message = "Internal server error",
                Errors = new List<string> { "An unexpected error occurred." }
            });
        }
    }

    /// <summary>
    /// Récupère un template spécifique
    /// GET /api/documents/templates/{id}
    /// Administrateurs avec agencyId : leurs templates + globaux.
    /// Administrateurs sans agencyId : UNIQUEMENT les templates globaux.
    /// Agences : leurs propres templates + globaux.
    /// </summary>
    [HttpGet("templates/{id}")]
    public async Task<ActionResult<ApiResponse<DocumentTemplateDto>>> GetTemplate(string id)
    {
        try
        {
            var allowedAgencyIds = GetAllowedAgencyIdsFromClaims();
            var role = GetUserRole();
            var isAdministrator = IsRole(role, "administrator");

            DocumentTemplate? template = null;

            if (allowedAgencyIds.Count > 0)
            {
                // Accès aux templates de toutes les agences rattachées + globaux
                template = await TryGetTemplateForAllowedAgenciesAsync(id, allowedAgencyIds);
            }
            else if (isAdministrator)
            {
                // Administrator sans agencyId : accès UNIQUEMENT aux templates globaux
                template = await _getTemplateUseCase.ExecuteAsync(id, null, activeOnly: true);
                if (template != null && !template.IsGlobal)
                {
                    template = null; // Rejeter les templates non-globaux
                }
            }
            else
            {
                // Autre utilisateur sans agencyId : erreur
                return Unauthorized(new ApiResponse<DocumentTemplateDto>
                {
                    Success = false,
                    Message = "Agency ID not found in token"
                });
            }

            if (template == null)
            {
                return NotFound(new ApiResponse<DocumentTemplateDto>
                {
                    Success = false,
                    Message = "Template not found"
                });
            }

            return Ok(new ApiResponse<DocumentTemplateDto>
            {
                Success = true,
                Message = "Template retrieved successfully",
                Data = MapToDto(template)
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error retrieving template {TemplateId}", id);
            return StatusCode(500, new ApiResponse<DocumentTemplateDto>
            {
                Success = false,
                Message = "Internal server error"
            });
        }
    }

    /// <summary>
    /// Génère un aperçu PDF du template avec des données fictives
    /// GET /api/documents/templates/{id}/preview
    /// Administrateurs avec agencyId : aperçu de leurs templates + globaux.
    /// Administrateurs sans agencyId : UNIQUEMENT aperçu des templates globaux.
    /// Agences : aperçu de leurs propres templates + globaux.
    /// </summary>
    [HttpGet("templates/{id}/preview")]
    public async Task<IActionResult> PreviewTemplate(string id)
    {
        try
        {
            var allowedAgencyIds = GetAllowedAgencyIdsFromClaims();
            var role = GetUserRole();
            var isAdministrator = IsRole(role, "administrator");

            DocumentTemplate? template = null;
            var effectiveAgencyId = string.Empty;

            if (allowedAgencyIds.Count > 0)
            {
                // Accès aux templates de toutes les agences rattachées + globaux
                template = await TryGetTemplateForAllowedAgenciesAsync(id, allowedAgencyIds);
                effectiveAgencyId = allowedAgencyIds[0];
            }
            else if (isAdministrator)
            {
                // Administrator sans agencyId : accès UNIQUEMENT aux templates globaux
                template = await _getTemplateUseCase.ExecuteAsync(id, null, activeOnly: true);
                if (template != null && !template.IsGlobal)
                {
                    template = null; // Rejeter les templates non-globaux
                }
            }
            else
            {
                // Autre utilisateur sans agencyId : erreur
                return Unauthorized(new { message = "Agency ID not found in token" });
            }

            if (template == null)
            {
                return NotFound(new { message = "Template not found" });
            }

            _logger.LogInformation("Generating preview for template {TemplateId}", id);

            // Preview for global templates can be requested by administrators
            // without an agencyId claim. Use a safe storage/enrichment scope.
            if (string.IsNullOrWhiteSpace(effectiveAgencyId))
            {
                effectiveAgencyId = !string.IsNullOrWhiteSpace(template.AgencyId)
                    ? template.AgencyId
                    : "global";
            }

            // Données fictives pour l'aperçu
            var mockData = new Dictionary<string, object?>
            {
                ["property"] = new
                {
                    title = "Appartement T3 avec balcon",
                    description = "Bel appartement lumineux de 75m² situé au 2ème étage",
                    type = "Appartement",
                    transactionType = "Vente",
                    price = "250 000",
                    livingArea = "75",
                    landArea = "0",
                    rooms = "4",
                    bedrooms = "3",
                    bathrooms = "1",
                    floor = "2ème étage",
                    constructionYear = "2010",
                    energyDiagnosis = "C",
                    address = new
                    {
                        street = "12 rue de la Paix",
                        city = "Paris",
                        zipCode = "75001",
                        country = "France"
                    },
                    medias = new[]
                    {
                        new
                        {
                            id = "media-preview-1",
                            url = "https://via.placeholder.com/1200x800?text=Photo+1",
                            type = "photo",
                            description = "Salon lumineux",
                            order = 0
                        },
                        new
                        {
                            id = "media-preview-2",
                            url = "https://via.placeholder.com/1200x800?text=Photo+2",
                            type = "photo",
                            description = "Chambre principale",
                            order = 1
                        }
                    }
                },
                ["owner"] = new
                {
                    firstName = "Jean",
                    lastName = "Dupont",
                    fullName = "Jean Dupont",
                    email = "jean.dupont@email.com",
                    phone = "06 12 34 56 78",
                    address = "12 rue de la Paix, 75001 Paris"
                },
                ["contact"] = new
                {
                    firstName = "Marie",
                    lastName = "Martin",
                    fullName = "Marie Martin",
                    email = "marie.martin@email.com",
                    phone = "06 98 76 54 32",
                    role = "Acheteur"
                },
                ["agent"] = new
                {
                    firstName = "Sophie",
                    lastName = "Bernard",
                    fullName = "Sophie Bernard",
                    email = "sophie.bernard@agence.com",
                    phone = "01 23 45 67 89",
                    title = "Agent immobilier"
                },
                ["agency"] = new
                {
                    name = "Kayon Immobilier",
                    logo = BuildInlinePreviewLogoDataUri(),
                    email = "contact@kayon.com",
                    phone = "01 23 45 67 89",
                    address = "10 avenue des Champs-Élysées, 75008 Paris",
                    website = "www.kayon.com",
                    siret = "123 456 789 00012"
                },
                ["transaction"] = new
                {
                    id = "TRX-2024-001",
                    date = DateTime.Now.ToString("dd/MM/yyyy"),
                    amount = "250 000",
                    commission = "12 500",
                    status = "En cours"
                },
                ["date"] = new
                {
                    today = DateTime.Now.ToString("dd/MM/yyyy"),
                    now = DateTime.Now.ToString("dd/MM/yyyy HH:mm"),
                    year = DateTime.Now.Year.ToString(),
                    month = GetFrenchMonthName(DateTime.Now.Month),
                    day = DateTime.Now.Day.ToString()
                }
            };

            // Générer le document avec les données fictives
            var generatedDoc = await _generationService.GenerateDocumentAsync(
                id,
                mockData,
                effectiveAgencyId,
                propertyId: null,
                ownerId: null,
                generatedBy: User.FindFirst(ClaimTypes.NameIdentifier)?.Value,
                outputFileName: $"preview_{id}.pdf"
            );

            if (generatedDoc.Status != "success")
            {
                return BadRequest(new { message = "Preview generation failed", error = generatedDoc.ErrorMessage });
            }

            // Récupérer le fichier PDF
            var filePath = ExtractFilePathFromUrl(generatedDoc.FileUrl);
            var fileBytes = await _fileStorageService.ReadFileAsync(filePath);

            return File(fileBytes, "application/pdf", $"preview_{template.Name}.pdf");
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error generating preview for template {TemplateId}", id);
            return StatusCode(500, new { message = "Error generating preview" });
        }
    }

    /// <summary>
    /// Upload un nouveau template HTML
    /// POST /api/documents/templates/upload
    /// Content-Type: multipart/form-data
    /// Autorisé : Superadmin (peut créer globaux) + Agences + Administrateurs avec agencyId (pour leur agence)
    /// </summary>
    [HttpPost("templates/upload")]
    public async Task<ActionResult<ApiResponse<UploadHtmlTemplateResponse>>> UploadHtmlTemplate(
        [FromForm] string name,
        [FromForm] string? description,
        [FromForm] string type,
        [FromForm] DocumentTemplateCategory category,
        [FromForm] string? propertyType,
        [FromForm] string? transactionType,
        IFormFile htmlFile)
    {
        try
        {
            var agencyId = User.FindFirst("agencyId")?.Value;
            agencyId = string.IsNullOrWhiteSpace(agencyId) ? null : agencyId.Trim();

            var role = GetUserRole();
            var isSuperAdmin = IsRole(role, "superadmin");
            var isAdministrator = IsRole(role, "administrator");

            // Un admin sans agencyId ne peut rien créer
            if (isAdministrator && string.IsNullOrEmpty(agencyId))
                return StatusCode(403, new ApiResponse<UploadHtmlTemplateResponse>
                {
                    Success = false,
                    Message = "Administrators must be associated with an agency to create templates."
                });

            // Si ce n'est pas un superadmin ET pas d'agencyId → erreur
            if (!isSuperAdmin && string.IsNullOrEmpty(agencyId))
                return StatusCode(403, new ApiResponse<UploadHtmlTemplateResponse>
                {
                    Success = false,
                    Message = "No active agency association found for this user."
                });

            // Validation format agencyId quand fourni
            if (!string.IsNullOrWhiteSpace(agencyId) && !MongoDB.Bson.ObjectId.TryParse(agencyId, out _))
            {
                return BadRequest(new ApiResponse<UploadHtmlTemplateResponse>
                {
                    Success = false,
                    Message = "AgencyId invalide. Format ObjectId attendu."
                });
            }

            // Validation du fichier
            if (htmlFile == null || htmlFile.Length == 0)
            {
                return BadRequest(new ApiResponse<UploadHtmlTemplateResponse>
                {
                    Success = false,
                    Message = "HTML file is required",
                    Errors = new List<string> { "No file uploaded" }
                });
            }

            // Vérifie l'extension
            if (!htmlFile.FileName.EndsWith(".html", StringComparison.OrdinalIgnoreCase) &&
                !htmlFile.FileName.EndsWith(".htm", StringComparison.OrdinalIgnoreCase))
            {
                return BadRequest(new ApiResponse<UploadHtmlTemplateResponse>
                {
                    Success = false,
                    Message = "Only HTML files are allowed",
                    Errors = new List<string> { "File must have .html or .htm extension" }
                });
            }

            // Limite de taille (500 KB)
            if (htmlFile.Length > 500 * 1024)
            {
                return BadRequest(new ApiResponse<UploadHtmlTemplateResponse>
                {
                    Success = false,
                    Message = "File too large",
                    Errors = new List<string> { "HTML file must be less than 500 KB" }
                });
            }

            _logger.LogInformation(
                "HTML template upload requested by agency {AgencyId}. File: {FileName}, Size: {FileSize} bytes",
                agencyId,
                htmlFile.FileName,
                htmlFile.Length);

            // Upload et création du template
            using var stream = htmlFile.OpenReadStream();
            var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
            var template = await _uploadTemplateUseCase.ExecuteAsync(
                agencyId,
                name,
                description,
                type,
                category,
                propertyType,
                transactionType,
                stream,
                htmlFile.FileName,
                userId,
                isGlobal: isSuperAdmin);

            var response = new UploadHtmlTemplateResponse
            {
                TemplateId = template.Id ?? string.Empty,
                Name = template.Name,
                Category = template.Category,
                HtmlUrl = template.HtmlUrl,
                DetectedVariables = template.Variables.Select(v => v.Name).ToList(),
                ValidationWarnings = new List<string>(), // Ajouter warnings si besoin
                FileSizeBytes = template.FileSize
            };

            return Ok(new ApiResponse<UploadHtmlTemplateResponse>
            {
                Success = true,
                Message = "Template uploaded successfully",
                Data = response
            });
        }
        catch (InvalidOperationException ex)
        {
            // Erreur de validation HTML
            _logger.LogWarning(ex, "HTML validation failed");
            return BadRequest(new ApiResponse<UploadHtmlTemplateResponse>
            {
                Success = false,
                Message = "Invalid HTML template",
                Errors = new List<string> { "Template validation failed." }
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error uploading HTML template");
            return StatusCode(500, new ApiResponse<UploadHtmlTemplateResponse>
            {
                Success = false,
                Message = "Internal server error",
                Errors = new List<string> { "An unexpected error occurred." }
            });
        }
    }

    /// <summary>
    /// Met à jour un template
    /// PUT /api/documents/templates/{id}
    /// Autorisé : Agences + Administrateurs avec agencyId (pour leur agence uniquement)
    /// </summary>
    [HttpPut("templates/{id}")]
    public async Task<ActionResult<ApiResponse<DocumentTemplateDto>>> UpdateTemplate(
        string id,
        [FromBody] UpdateTemplateRequest request)
    {
        try
        {
            var agencyId = User.FindFirst("agencyId")?.Value;
            var role = GetUserRole();
            var isSuperAdmin = IsRole(role, "superadmin");

            // Superadmin sans agencyId : peut modifier uniquement les templates globaux.
            // Sinon, agencyId obligatoire pour modifier les templates d'agence.
            if (!isSuperAdmin && string.IsNullOrEmpty(agencyId))
                return Unauthorized(new ApiResponse<DocumentTemplateDto>
                {
                    Success = false,
                    Message = "Agency ID not found in token"
                });

            var updated = await _updateTemplateUseCase.ExecuteAsync(
                id,
                agencyId,
                request,
                globalOnly: isSuperAdmin && string.IsNullOrWhiteSpace(agencyId));
            if (updated == null)
            {
                return NotFound(new ApiResponse<DocumentTemplateDto>
                {
                    Success = false,
                    Message = "Template not found"
                });
            }

            return Ok(new ApiResponse<DocumentTemplateDto>
            {
                Success = true,
                Message = "Template updated successfully",
                Data = MapToDto(updated)
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error updating template {TemplateId}", id);
            return StatusCode(500, new ApiResponse<DocumentTemplateDto>
            {
                Success = false,
                Message = "Internal server error",
                Errors = new List<string> { "An unexpected error occurred." }
            });
        }
    }

    /// <summary>
    /// Met à jour le contenu HTML d'un template existant
    /// PUT /api/documents/templates/{id}/html
    /// Content-Type: multipart/form-data
    /// Autorisé : Agences + Administrateurs avec agencyId (pour leur agence uniquement)
    /// </summary>
    [HttpPut("templates/{id}/html")]
    public async Task<ActionResult<ApiResponse<DocumentTemplateDto>>> UpdateTemplateHtml(
        string id,
        IFormFile htmlFile)
    {
        try
        {
            var agencyId = User.FindFirst("agencyId")?.Value;
            var role = GetUserRole();
            var isSuperAdmin = IsRole(role, "superadmin");

            // Superadmin sans agencyId : peut modifier uniquement les templates globaux.
            // Sinon, agencyId obligatoire pour modifier les templates d'agence.
            if (!isSuperAdmin && string.IsNullOrEmpty(agencyId))
                return Unauthorized(new ApiResponse<DocumentTemplateDto>
                {
                    Success = false,
                    Message = "Agency ID not found in token"
                });

            // Validation du fichier
            if (htmlFile == null || htmlFile.Length == 0)
            {
                return BadRequest(new ApiResponse<DocumentTemplateDto>
                {
                    Success = false,
                    Message = "HTML file is required",
                    Errors = new List<string> { "No file uploaded" }
                });
            }

            // Vérifie l'extension
            if (!htmlFile.FileName.EndsWith(".html", StringComparison.OrdinalIgnoreCase) &&
                !htmlFile.FileName.EndsWith(".htm", StringComparison.OrdinalIgnoreCase))
            {
                return BadRequest(new ApiResponse<DocumentTemplateDto>
                {
                    Success = false,
                    Message = "Only HTML files are allowed",
                    Errors = new List<string> { "File must have .html or .htm extension" }
                });
            }

            // Limite de taille (500 KB)
            if (htmlFile.Length > 500 * 1024)
            {
                return BadRequest(new ApiResponse<DocumentTemplateDto>
                {
                    Success = false,
                    Message = "File too large",
                    Errors = new List<string> { "HTML file must be less than 500 KB" }
                });
            }

            _logger.LogInformation(
                "HTML template content update requested for template {TemplateId} by agency {AgencyId}",
                id,
                agencyId);

            // Mettre à jour le contenu HTML
            using var stream = htmlFile.OpenReadStream();
            var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
            var updated = await _updateHtmlContentUseCase.ExecuteAsync(
                id,
                agencyId,
                stream,
                htmlFile.FileName,
                userId,
                globalOnly: isSuperAdmin && string.IsNullOrWhiteSpace(agencyId));

            if (updated == null)
            {
                return NotFound(new ApiResponse<DocumentTemplateDto>
                {
                    Success = false,
                    Message = "Template not found or access denied"
                });
            }

            return Ok(new ApiResponse<DocumentTemplateDto>
            {
                Success = true,
                Message = "Template HTML content updated successfully",
                Data = MapToDto(updated)
            });
        }
        catch (InvalidOperationException ex)
        {
            // Erreur de validation HTML
            _logger.LogWarning(ex, "HTML validation failed for template {TemplateId}", id);
            return BadRequest(new ApiResponse<DocumentTemplateDto>
            {
                Success = false,
                Message = "Invalid HTML template",
                Errors = new List<string> { "Template validation failed." }
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error updating HTML content for template {TemplateId}", id);
            return StatusCode(500, new ApiResponse<DocumentTemplateDto>
            {
                Success = false,
                Message = "Internal server error",
                Errors = new List<string> { "An unexpected error occurred." }
            });
        }
    }

    /// <summary>
    /// Supprime un template.
    /// Superadmin : peut supprimer UNIQUEMENT les templates globaux (sans agencyId).
    /// Administrator avec agencyId : peut supprimer UNIQUEMENT ses propres templates (pas les globaux).
    /// Administrator sans agencyId : pas d'accès en suppression.
    /// Agence : peut supprimer ses propres templates uniquement.
    /// DELETE /api/documents/templates/{id}
    /// </summary>
    [HttpDelete("templates/{id}")]
    public async Task<ActionResult<ApiResponse<object>>> DeleteTemplate(string id)
    {
        try
        {
            var agencyId = User.FindFirst("agencyId")?.Value;
            var role = GetUserRole();
            var isSuperAdmin = IsRole(role, "superadmin");
            var isAdministrator = IsRole(role, "administrator");

            // Administrator sans agencyId ne peut rien supprimer
            if (isAdministrator && string.IsNullOrEmpty(agencyId))
                return StatusCode(403, new ApiResponse<object>
                {
                    Success = false,
                    Message = "Administrators must be associated with an agency to delete templates."
                });

            // SuperAdmin supprime les templates globaux uniquement
            // Autres suppriment les leurs
            var scopedAgencyId = isSuperAdmin ? null : agencyId;

            var deleted = await _deleteTemplateUseCase.ExecuteAsync(id, scopedAgencyId, globalOnly: isSuperAdmin);
            if (!deleted)
                return NotFound(new ApiResponse<object>
                {
                    Success = false,
                    Message = isSuperAdmin
                        ? "Template not found or is not a global template"
                        : "Template not found or does not belong to your agency"
                });

            return Ok(new ApiResponse<object> { Success = true, Message = "Template deleted successfully" });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error deleting template {TemplateId}", id);
            return StatusCode(500, new ApiResponse<object>
            {
                Success = false,
                Message = "Internal server error",
                Errors = new List<string> { "An unexpected error occurred." }
            });
        }
    }

    /// <summary>
    /// Rend un template global (single)
    /// PATCH /api/documents/templates/{id}/make-global
    /// Autorisé : Superadmin uniquement
    /// </summary>
    [Authorize]
    [HttpPatch("templates/{id}/make-global")]
    public async Task<ActionResult<ApiResponse<object>>> MakeTemplateGlobal(
        string id,
        [FromQuery] string agencyId)
    {
        try
        {
            var role = GetUserRole();
            var isSuperAdmin = IsRole(role, "superadmin");

            // Seul superadmin peut rendre les templates globaux
            if (!isSuperAdmin)
                return StatusCode(403, new ApiResponse<object>
                {
                    Success = false,
                    Message = "Only superadmins can make templates global."
                });

            if (string.IsNullOrEmpty(agencyId))
                return BadRequest(new ApiResponse<object>
                {
                    Success = false,
                    Message = "agencyId is required"
                });

            if (!MongoDB.Bson.ObjectId.TryParse(agencyId, out _))
                return BadRequest(new ApiResponse<object>
                {
                    Success = false,
                    Message = "agencyId invalide. Format ObjectId attendu."
                });

            var updated = await _makeTemplateGlobalUseCase.ExecuteAsync(id, agencyId);
            if (!updated)
            {
                return NotFound(new ApiResponse<object>
                {
                    Success = false,
                    Message = "Template not found or already global"
                });
            }

            return Ok(new ApiResponse<object>
            {
                Success = true,
                Message = "Template marked as global"
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error making template global {TemplateId}", id);
            return StatusCode(500, new ApiResponse<object>
            {
                Success = false,
                Message = "Internal server error",
                Errors = new List<string> { "An unexpected error occurred." }
            });
        }
    }

    /// <summary>
    /// Rend plusieurs templates globaux (batch)
    /// PATCH /api/documents/templates/make-global?agencyId=...&category=Mandats
    /// Autorisé : Superadmin uniquement
    /// </summary>
    [Authorize]
    [HttpPatch("templates/make-global")]
    public async Task<ActionResult<ApiResponse<object>>> MakeTemplatesGlobal(
        [FromQuery] string agencyId,
        [FromQuery] DocumentTemplateCategory? category = null)
    {
        try
        {
            var role = GetUserRole();
            var isSuperAdmin = IsRole(role, "superadmin");

            // Seul superadmin peut rendre les templates globaux
            if (!isSuperAdmin)
                return StatusCode(403, new ApiResponse<object>
                {
                    Success = false,
                    Message = "Only superadmins can make templates global."
                });

            if (string.IsNullOrEmpty(agencyId))
                return BadRequest(new ApiResponse<object>
                {
                    Success = false,
                    Message = "agencyId is required"
                });

            if (!MongoDB.Bson.ObjectId.TryParse(agencyId, out _))
                return BadRequest(new ApiResponse<object>
                {
                    Success = false,
                    Message = "agencyId invalide. Format ObjectId attendu."
                });

            var modifiedCount = await _makeTemplatesGlobalUseCase.ExecuteAsync(agencyId, category);

            return Ok(new ApiResponse<object>
            {
                Success = true,
                Message = $"{modifiedCount} template(s) marked as global",
                Data = new { modifiedCount }
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error making templates global for agency {AgencyId}", agencyId);
            return StatusCode(500, new ApiResponse<object>
            {
                Success = false,
                Message = "Internal server error",
                Errors = new List<string> { "An unexpected error occurred." }
            });
        }
    }

    /// <summary>
    /// Génère un nouveau document à partir d'un template
    /// POST /api/documents/generate
    /// </summary>
    [HttpPost("generate")]
    public async Task<ActionResult<ApiResponse<GenerateDocumentResponse>>> GenerateDocument(
        [FromBody] GenerateDocumentRequest request)
    {
        try
        {
            // Validation
            if (string.IsNullOrEmpty(request.TemplateId))
                return BadRequest(new ApiResponse<GenerateDocumentResponse>
                {
                    Success = false,
                    Message = "Template ID is required",
                    Errors = new List<string> { "templateId cannot be empty" }
                });

            if (request.Data == null || request.Data.Count == 0)
                return BadRequest(new ApiResponse<GenerateDocumentResponse>
                {
                    Success = false,
                    Message = "Data is required",
                    Errors = new List<string> { "data dictionary cannot be empty" }
                });

            // Récupère l'agencyId et userId depuis le token
            var agencyId = User.FindFirst("agencyId")?.Value;
            var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;

            if (string.IsNullOrEmpty(agencyId))
                return Unauthorized(new ApiResponse<GenerateDocumentResponse>
                {
                    Success = false,
                    Message = "Agency ID not found in token"
                });

            _logger.LogInformation(
                "Document generation requested by user {UserId} for agency {AgencyId}",
                userId,
                agencyId);

            // Génère le document
            var generatedDoc = await _generationService.GenerateDocumentAsync(
                request.TemplateId,
                request.Data,
                agencyId,
                request.PropertyId,
                request.OwnerId,
                userId,
                request.OutputFileName);

            var response = new GenerateDocumentResponse
            {
                DocumentId = generatedDoc.Id ?? string.Empty,
                Status = generatedDoc.Status,
                FileUrl = BuildDocumentDownloadUrl(generatedDoc.Id),
                FileName = generatedDoc.Name,
                FileSize = generatedDoc.FileSize,
                ErrorMessage = generatedDoc.ErrorMessage ?? string.Empty
            };

            return Ok(new ApiResponse<GenerateDocumentResponse>
            {
                Success = true,
                Message = "Document generated successfully",
                Data = response
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error generating document");
            return StatusCode(500, new ApiResponse<GenerateDocumentResponse>
            {
                Success = false,
                Message = "Error generating document",
                Errors = new List<string> { "An unexpected error occurred." }
            });
        }
    }

    /// <summary>
    /// Liste les documents générés par l'agence
    /// GET /api/documents/generated
    /// </summary>
    [HttpGet("generated")]
    public async Task<ActionResult<ApiResponse<List<GeneratedDocumentDto>>>> GetGeneratedDocuments()
    {
        try
        {
            var agencyId = User.FindFirst("agencyId")?.Value;
            if (string.IsNullOrEmpty(agencyId))
                return Unauthorized(new ApiResponse<List<GeneratedDocumentDto>>
                {
                    Success = false,
                    Message = "Agency ID not found in token"
                });

            var documents = await _generationService.GetGeneratedDocumentsByAgencyAsync(agencyId);

            var dtos = documents.Select(d => new GeneratedDocumentDto
            {
                Id = d.Id,
                TemplateName = d.TemplateId,
                Name = d.Name,
                FileUrl = BuildDocumentDownloadUrl(d.Id),
                FileSize = d.FileSize,
                Status = d.Status,
                ErrorMessage = d.ErrorMessage,
                GeneratedBy = d.GeneratedBy,
                GeneratedAt = d.GeneratedAt,
                DownloadCount = d.DownloadCount
            }).ToList();

            return Ok(new ApiResponse<List<GeneratedDocumentDto>>
            {
                Success = true,
                Message = "Generated documents retrieved successfully",
                Data = dtos
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error retrieving generated documents");
            return StatusCode(500, new ApiResponse<List<GeneratedDocumentDto>>
            {
                Success = false,
                Message = "Internal server error"
            });
        }
    }

    /// <summary>
    /// Télécharge un document généré
    /// GET /api/documents/download/{documentId}
    /// </summary>
    [HttpGet("download/{documentId}")]
    public async Task<IActionResult> DownloadDocument(
        string documentId,
        [FromQuery] long? expires = null,
        [FromQuery] string? sig = null)
    {
        try
        {
            var signingKey = ResolveDownloadSigningKey();
            if (!string.IsNullOrWhiteSpace(signingKey))
            {
                if (!expires.HasValue || string.IsNullOrWhiteSpace(sig))
                {
                    return Unauthorized("Signed download URL is required.");
                }

                var now = DateTimeOffset.UtcNow.ToUnixTimeSeconds();
                if (expires.Value < now)
                {
                    return Unauthorized("Download link has expired.");
                }

                if (!IsValidDownloadSignature(documentId, expires.Value, sig!, signingKey))
                {
                    return Unauthorized("Invalid download signature.");
                }
            }

            var role = GetUserRole();
            var isSuperAdmin = IsRole(role, "superadmin");
            var allowedAgencyIds = GetAllowedAgencyIdsFromClaims();

            if (!isSuperAdmin && allowedAgencyIds.Count == 0)
            {
                return Unauthorized("Agency ID not found in token");
            }

            var document = await _generationService.GetGeneratedDocumentAsync(documentId);
            if (document == null)
                return NotFound("Document not found");

            if (document.Status != "success")
                return BadRequest("Document generation failed");

            if (!isSuperAdmin)
            {
                var documentAgencyId = document.AgencyId?.Trim();
                if (string.IsNullOrWhiteSpace(documentAgencyId) ||
                    !allowedAgencyIds.Contains(documentAgencyId, StringComparer.OrdinalIgnoreCase))
                {
                    return Forbid();
                }
            }

            // Incrémente le compteur de téléchargement
            await _generationService.UpdateDownloadCountAsync(documentId);

            // Récupère le fichier
            var filePath = ExtractFilePathFromUrl(document.FileUrl);
            var fileBytes = await _fileStorageService.ReadFileAsync(filePath);

            return File(fileBytes, "application/pdf", document.Name);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error downloading document {DocumentId}", documentId);
            return StatusCode(500, new { error = "Error downloading document" });
        }
    }

    /// <summary>
    /// Mappe un modèle DocumentTemplate vers son DTO
    /// </summary>
    private DocumentTemplateDto MapToDto(DocumentTemplate template)
    {
        return new DocumentTemplateDto
        {
            Id = template.Id,
            Name = template.Name,
            Description = template.Description,
            Type = template.Type,
            Category = template.Category,
            PropertyType = template.PropertyType,
            TransactionType = template.TransactionType,
            FileUrl = template.HtmlUrl,
            FileSize = template.FileSize,
            Variables = template.Variables
                .Select(v => new TemplateVariableDto
                {
                    Name = v.Name,
                    Type = v.Type,
                    Description = v.Description,
                    Required = v.Required,
                    Example = v.Example
                })
                .ToList(),
            CreatedBy = template.CreatedBy,
            CreatedAt = template.CreatedAt,
            UpdatedAt = template.UpdatedAt,
            Version = template.Version,
            IsActive = template.IsActive,
            IsGlobal = template.IsGlobal,
            AgencyId = template.AgencyId
        };
    }

    private string GetUserRole()
    {
        return User.FindFirst("role")?.Value
            ?? User.FindFirst(ClaimTypes.Role)?.Value
            ?? string.Empty;
    }

    private static bool IsRole(string role, string expected)
    {
        return string.Equals(role, expected, StringComparison.OrdinalIgnoreCase);
    }

    private List<string> GetAllowedAgencyIdsFromClaims()
    {
        var values = new List<string>();

        var agencyIdsClaim = User.FindFirst("agencyIds")?.Value;
        if (!string.IsNullOrWhiteSpace(agencyIdsClaim))
        {
            values.AddRange(
                agencyIdsClaim
                    .Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries)
                    .Where(x => !string.IsNullOrWhiteSpace(x)));
        }

        var agencyIdClaim = User.FindFirst("agencyId")?.Value;
        if (!string.IsNullOrWhiteSpace(agencyIdClaim))
        {
            values.Add(agencyIdClaim);
        }

        return values
            .Distinct(StringComparer.OrdinalIgnoreCase)
            .ToList();
    }

    private async Task<List<DocumentTemplate>> LoadTemplatesForAllowedAgenciesAsync(IEnumerable<string> allowedAgencyIds)
    {
        var byId = new Dictionary<string, DocumentTemplate>(StringComparer.OrdinalIgnoreCase);

        foreach (var agencyId in allowedAgencyIds.Where(x => !string.IsNullOrWhiteSpace(x)).Distinct(StringComparer.OrdinalIgnoreCase))
        {
            var templates = await _listTemplatesUseCase.ExecuteAsync(agencyId, activeOnly: true);
            foreach (var template in templates)
            {
                if (string.IsNullOrWhiteSpace(template.Id))
                {
                    continue;
                }

                byId[template.Id] = template;
            }
        }

        return byId.Values.ToList();
    }

    private async Task<DocumentTemplate?> TryGetTemplateForAllowedAgenciesAsync(string templateId, IEnumerable<string> allowedAgencyIds)
    {
        foreach (var agencyId in allowedAgencyIds.Where(x => !string.IsNullOrWhiteSpace(x)).Distinct(StringComparer.OrdinalIgnoreCase))
        {
            var template = await _getTemplateUseCase.ExecuteAsync(templateId, agencyId, activeOnly: true);
            if (template != null)
            {
                return template;
            }
        }

        return null;
    }

    /// <summary>
    /// Extrait le chemin du fichier depuis son URL en retirant le PublicBaseUrl
    /// Exemple: http://localhost:8083/documents/documents/xyz.pdf -> documents/xyz.pdf
    /// </summary>
    private string ExtractFilePathFromUrl(string fileUrl)
    {
        var uri = new Uri(fileUrl);
        var publicBaseUri = new Uri(_storageSettings.PublicBaseUrl);
        
        // Retire le chemin de base de l'URL publique
        var relativePath = uri.AbsolutePath.TrimStart('/');
        var basePath = publicBaseUri.AbsolutePath.TrimStart('/');
        
        if (!string.IsNullOrEmpty(basePath) && relativePath.StartsWith(basePath))
        {
            relativePath = relativePath.Substring(basePath.Length).TrimStart('/');
        }
        
        return relativePath;
    }

    private string BuildDocumentDownloadUrl(string? documentId)
    {
        if (string.IsNullOrWhiteSpace(documentId))
        {
            return string.Empty;
        }

        var basePath = $"/api/documents/download/{documentId}";
        var signingKey = ResolveDownloadSigningKey();
        var querySuffix = string.Empty;

        if (!string.IsNullOrWhiteSpace(signingKey))
        {
            var ttlMinutes = _storageSettings.DownloadUrlTtlMinutes <= 0
                ? 15
                : _storageSettings.DownloadUrlTtlMinutes;
            var expires = DateTimeOffset.UtcNow.AddMinutes(ttlMinutes).ToUnixTimeSeconds();
            var sig = ComputeDownloadSignature(documentId, expires, signingKey);
            querySuffix = $"?expires={expires}&sig={Uri.EscapeDataString(sig)}";
        }

        var request = HttpContext?.Request;
        if (request != null)
        {
            var scheme = request.Headers["X-Forwarded-Proto"].FirstOrDefault();
            var host = request.Headers["X-Forwarded-Host"].FirstOrDefault();

            scheme = string.IsNullOrWhiteSpace(scheme) ? request.Scheme : scheme;
            host = string.IsNullOrWhiteSpace(host) ? request.Host.Value : host;

            if (!string.IsNullOrWhiteSpace(host))
            {
                return $"{scheme}://{host}{request.PathBase}{basePath}{querySuffix}";
            }
        }

        return $"{basePath}{querySuffix}";
    }

    private string ResolveDownloadSigningKey()
    {
        var envKey = Environment.GetEnvironmentVariable("DOCUMENT_DOWNLOAD_SIGNING_KEY");
        if (!string.IsNullOrWhiteSpace(envKey))
        {
            return envKey.Trim();
        }

        return _storageSettings.DownloadUrlSigningKey?.Trim() ?? string.Empty;
    }

    private static string ComputeDownloadSignature(string documentId, long expires, string signingKey)
    {
        var payload = $"{documentId}:{expires}";
        var keyBytes = Encoding.UTF8.GetBytes(signingKey);
        var payloadBytes = Encoding.UTF8.GetBytes(payload);

        using var hmac = new HMACSHA256(keyBytes);
        var hash = hmac.ComputeHash(payloadBytes);
        return Convert.ToBase64String(hash);
    }

    private static bool IsValidDownloadSignature(string documentId, long expires, string providedSignature, string signingKey)
    {
        var expected = ComputeDownloadSignature(documentId, expires, signingKey);
        var expectedBytes = Encoding.UTF8.GetBytes(expected);
        var providedBytes = Encoding.UTF8.GetBytes(providedSignature);

        return CryptographicOperations.FixedTimeEquals(expectedBytes, providedBytes);
    }

    private static string BuildInlinePreviewLogoDataUri()
    {
        // Keep preview logo fully offline to avoid broken rendering when external HTTP calls are blocked.
        const string svg = "<svg xmlns='http://www.w3.org/2000/svg' width='200' height='80' viewBox='0 0 200 80'><rect width='200' height='80' rx='10' fill='#0f172a'/><text x='100' y='50' fill='white' font-size='28' font-family='Segoe UI, Arial, sans-serif' text-anchor='middle' dominant-baseline='middle'>Kayon</text></svg>";
        return $"data:image/svg+xml;charset=utf-8,{Uri.EscapeDataString(svg)}";
    }

    /// <summary>
    /// Retourne le nom du mois en français (compatible avec globalization-invariant mode)
    /// </summary>
    private static string GetFrenchMonthName(int month)
    {
        return month switch
        {
            1 => "janvier",
            2 => "février",
            3 => "mars",
            4 => "avril",
            5 => "mai",
            6 => "juin",
            7 => "juillet",
            8 => "août",
            9 => "septembre",
            10 => "octobre",
            11 => "novembre",
            12 => "décembre",
            _ => ""
        };
    }
}
