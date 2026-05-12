using Kayon.Api.Models;
using Kayon.Api.Services;
using Kayon.Api.DTOs;
using Kayon.Api.Configurations;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Authorization;
using System.Security.Claims;
using Microsoft.Extensions.Options;
using Azure.Storage.Blobs;

namespace Kayon.Api.Controllers
{
    /// <summary>
    /// API controller for managing agencies.
    /// </summary>
    [ApiController]
    [Route("api/[controller]")]
    public class AgenciesController : ControllerBase
    {
        private readonly IAgencyService _agencyService;
        private readonly IUserService _userService;
        private readonly IUserAgencyService _userAgencyService;
        private readonly IAgencyOnboardingService _agencyOnboardingService;
        private readonly IFileStorage _fileStorage;
        private readonly StorageSettings _storageSettings;
        private readonly ILogger<AgenciesController> _logger;

        public AgenciesController(
            IAgencyService agencyService,
            IUserService userService,
            IUserAgencyService userAgencyService,
            IAgencyOnboardingService agencyOnboardingService,
            IFileStorage fileStorage,
            IOptions<StorageSettings> storageOptions,
            ILogger<AgenciesController> logger)
        {
            _agencyService = agencyService;
            _userService = userService;
            _userAgencyService = userAgencyService;
            _agencyOnboardingService = agencyOnboardingService;
            _fileStorage = fileStorage;
            _storageSettings = storageOptions.Value;
            _logger = logger;
        }
            [HttpPost("{agencyId}/users")]
            [Authorize]
            public async Task<ActionResult<UserDto>> CreateUserForAgency(string agencyId, [FromBody] CreateAgencyUserDto dto)
            {
                _logger.LogInformation($"CreateUserForAgency called for agency {agencyId}");
                var civility = Enum.TryParse<Civility>(dto.Civility, out var civ) ? civ : Civility.Mr;
                var role = Enum.TryParse<UserRole>(dto.Role, out var userRole) ? userRole : UserRole.Commercial;
                if (role == UserRole.Administrator || role == UserRole.SuperAdmin)
                {
                    return BadRequest(new { message = "Administrator and SuperAdmin roles cannot be assigned to agency users." });
                }
                var user = new User
                {
                    Civility = civility,
                    FirstName = dto.FirstName,
                    LastName = dto.LastName,
                    Email = dto.Email,
                    PhoneNumber = dto.Phone,
                    Role = role,
                    IsActive = true,
                };
                var created = await _agencyOnboardingService.OnboardUserInAgencyAsync(agencyId, user, role);
                _logger.LogInformation($"CreateUserForAgency created user {created.Id} / {created.Role} ({created.Email}) for agency {agencyId}");

                var userDto = new UserDto
                {
                    Id = created.Id,
                    Email = created.Email,
                    FirstName = created.FirstName,
                    LastName = created.LastName,
                    Role = created.Role.ToString(),
                    ProfileImageUrl = created.ProfileImageUrl,
                    Phone = created.PhoneNumber,
                    IsActive = created.IsActive,
                    CreatedAt = created.CreatedAt,
                    LastLogin = created.LastLoginAt,
                    ThemeMode = created.ThemeMode.ToString(),
                    FullName = created.FullName,
                    RoleDisplayName = created.RoleDisplayName
                };
                return CreatedAtAction(nameof(GetAgencyUsers), new { id = agencyId }, userDto);
            }

        [HttpGet]
        [Authorize]
        public async Task<ActionResult> GetAll(
            [FromQuery] int page = 1,
            [FromQuery] int pageSize = 20,
            [FromQuery] string? search = null)
        {
            var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
            if (string.IsNullOrWhiteSpace(userId))
            {
                return Unauthorized("Utilisateur non authentifié");
            }

            var allowedAgencyIds = await GetAllowedAgencyIdsAsync(userId);

            if (allowedAgencyIds.Count == 0)
            {
                if (page == 1 && pageSize == 20 && string.IsNullOrEmpty(search))
                {
                    return Ok(Array.Empty<Agency>());
                }

                return Ok(new PagedResult<Agency>
                {
                    Items = Array.Empty<Agency>(),
                    TotalCount = 0,
                    Page = page,
                    PageSize = pageSize
                });
            }

            var allScopedAgencies = (await _agencyService.GetAllAsync())
                .Where(a => !string.IsNullOrWhiteSpace(a.Id) && allowedAgencyIds.Contains(a.Id!));

            if (!string.IsNullOrWhiteSpace(search))
            {
                var searchTerm = search.Trim();
                allScopedAgencies = allScopedAgencies.Where(a =>
                    (!string.IsNullOrWhiteSpace(a.LegalName) && a.LegalName.Contains(searchTerm, StringComparison.OrdinalIgnoreCase)) ||
                    (!string.IsNullOrWhiteSpace(a.Code) && a.Code.Contains(searchTerm, StringComparison.OrdinalIgnoreCase)) ||
                    (!string.IsNullOrWhiteSpace(a.Address?.City) && a.Address!.City!.Contains(searchTerm, StringComparison.OrdinalIgnoreCase))
                );
            }

            // Compatibilité historique: sans pagination explicite/recherche, retourner une liste.
            if (page == 1 && pageSize == 20 && string.IsNullOrEmpty(search))
            {
                return Ok(allScopedAgencies.ToList());
            }

            var scopedList = allScopedAgencies.ToList();
            var result = new PagedResult<Agency>
            {
                Items = scopedList.Skip((page - 1) * pageSize).Take(pageSize).ToList(),
                TotalCount = scopedList.Count,
                Page = page,
                PageSize = pageSize
            };

            return Ok(result);
        }

        [HttpGet("{id}")]
        [Authorize]
        public async Task<ActionResult<Agency>> GetById(string id)
        {
            var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
            if (string.IsNullOrWhiteSpace(userId))
            {
                return Unauthorized("Utilisateur non authentifié");
            }

            var allowedAgencyIds = await GetAllowedAgencyIdsAsync(userId);
            if (!allowedAgencyIds.Contains(id))
            {
                return Forbid();
            }

            var agency = await _agencyService.GetByIdAsync(id);
            if (agency == null) return NotFound();
            return Ok(agency);
        }

        [HttpPost("reserve-code")]
        [Authorize]
        public async Task<ActionResult<object>> ReserveCode()
        {
            var code = await _agencyService.ReserveNextAgencyCodeAsync();
            return Ok(new { code });
        }

        [HttpGet("{id}/users")]
        [Authorize]
        public async Task<ActionResult> GetAgencyUsers(
            string id,
            [FromQuery] int page = 1,
            [FromQuery] int pageSize = 20,
            [FromQuery] string? search = null)
        {
            _logger.LogInformation($"CONTROLLER: GetAgencyUsers called for agency {id}, page {page}, pageSize {pageSize}, search: {search}");
            
            // Vérifier que l'agence existe
            var agency = await _agencyService.GetByIdAsync(id);
            if (agency == null)
            {
                _logger.LogWarning($"Agency {id} not found");
                return NotFound(new { message = "Agency not found" });
            }

            // Récupérer les utilisateurs paginés
            var result = await _userService.GetByAgencyIdPagedAsync(id, page, pageSize, search);
            var userSummaries = result.Items
                .Select(u => $"{u.Id} | {u.FirstName} {u.LastName} | {u.Email} | {u.Role}")
                .ToArray();
            _logger.LogInformation($"GetAgencyUsers retrieved {userSummaries.Length} users for agency {id}: {string.Join("; ", userSummaries)}");
            _logger.LogInformation($"Returned {result.Items.Count()} users for agency {id}");
            return Ok(result);
        }

        [HttpPost]
        [Authorize]
        public async Task<ActionResult<Agency>> Create([FromBody] Agency agency)
        {
            // Récupérer l'ID de l'utilisateur courant depuis le JWT
            var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
            if (string.IsNullOrEmpty(userId))
                return Unauthorized("Utilisateur non authentifié");

            try
            {
                // Déléguer à AgencyOnboardingService qui gère la création avec rollback
                var created = await _agencyOnboardingService.CreateAgencyWithOnboardingAsync(userId, agency);
                _logger.LogInformation($"Agency {created.Id} created successfully with onboarding");
                return CreatedAtAction(nameof(GetById), new { id = created.Id }, created);
            }
            catch (KeyNotFoundException ex)
            {
                _logger.LogWarning($"User not found: {ex.Message}");
                return Unauthorized("Utilisateur non trouvé");
            }
            catch (InvalidOperationException ex)
            {
                _logger.LogError($"Failed to complete agency creation: {ex.Message}");
                return BadRequest(new { message = "Impossible de créer l'agence et l'association utilisateur" });
            }
            catch (Exception ex)
            {
                _logger.LogError($"Unexpected error during agency creation: {ex.Message}");
                return StatusCode(StatusCodes.Status500InternalServerError, new { message = "Erreur interne du serveur" });
            }
        }

        [HttpPut("{id}")]
        [Authorize]
        public async Task<IActionResult> Update(string id, [FromBody] Agency agency)
        {
            var existingAgency = await _agencyService.GetByIdAsync(id);
            if (existingAgency == null) return NotFound();

            agency.Id = id;
            if (string.IsNullOrWhiteSpace(agency.LogoUrl))
            {
                agency.LogoUrl = existingAgency.LogoUrl;
            }

            var updated = await _agencyService.UpdateAsync(id, agency);
            if (!updated) return NotFound();
            return NoContent();
        }

        [HttpDelete("{id}")]
        [Authorize]
        public async Task<IActionResult> Delete(string id)
        {
            var deleted = await _agencyService.DeleteAsync(id);
            if (!deleted) return NotFound();
            return NoContent();
        }

        /// <summary>
        /// Upload logo for an agency
        /// POST /api/agencies/{id}/logo
        /// </summary>
        [HttpGet("{id}/logo")]
        [AllowAnonymous]
        public async Task<IActionResult> GetLogo(string id)
        {
            try
            {
                // Prefer direct storage lookup so logo display does not depend on Mongo metadata.
                var directLogoUrl = await ResolveLogoUrlFromStorageAsync(id);
                if (!string.IsNullOrWhiteSpace(directLogoUrl))
                {
                    return Redirect(directLogoUrl);
                }

                // Legacy fallback: try metadata from agency document.
                try
                {
                    var agency = await _agencyService.GetByIdAsync(id);
                    if (agency != null && !string.IsNullOrWhiteSpace(agency.LogoUrl))
                    {
                        if (agency.LogoUrl.StartsWith("/", StringComparison.Ordinal))
                        {
                            return Redirect(agency.LogoUrl);
                        }

                        if (Uri.TryCreate(agency.LogoUrl, UriKind.Absolute, out _))
                        {
                            return Redirect(agency.LogoUrl);
                        }

                        return Redirect($"/uploads/{agency.LogoUrl.TrimStart('/')}");
                    }
                }
                catch (Exception ex)
                {
                    _logger.LogWarning(ex, "Failed to read agency metadata while resolving logo for agency {AgencyId}", id);
                }

                return NotFound(new { message = "No logo for this agency" });
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error retrieving logo for agency {AgencyId}", id);
                return StatusCode(StatusCodes.Status500InternalServerError,
                    new { message = "Error retrieving logo" });
            }
        }

        private async Task<string?> ResolveLogoUrlFromStorageAsync(string agencyId)
        {
            var extensions = new[] { ".png", ".jpg", ".jpeg", ".gif", ".webp", ".svg" };
            var logoFolderPrefix = $"agencies/{agencyId}/";

            if (_storageSettings.Provider.Equals("AzureBlob", StringComparison.OrdinalIgnoreCase))
            {
                if (string.IsNullOrWhiteSpace(_storageSettings.AzureConnectionString) ||
                    string.IsNullOrWhiteSpace(_storageSettings.AzureContainer))
                {
                    return null;
                }

                var container = new BlobContainerClient(
                    _storageSettings.AzureConnectionString,
                    _storageSettings.AzureContainer);

                // New format (aligned with properties): agencies/{agencyId}/{fileId}.{ext}
                Azure.Storage.Blobs.Models.BlobItem? latestBlob = null;
                await foreach (var blob in container.GetBlobsAsync(prefix: logoFolderPrefix))
                {
                    if (latestBlob == null)
                    {
                        latestBlob = blob;
                        continue;
                    }

                    var latestTs = latestBlob.Properties.LastModified ?? DateTimeOffset.MinValue;
                    var currentTs = blob.Properties.LastModified ?? DateTimeOffset.MinValue;
                    if (currentTs > latestTs)
                    {
                        latestBlob = blob;
                    }
                }

                if (latestBlob != null)
                {
                    var latestBlobClient = container.GetBlobClient(latestBlob.Name);
                    if (latestBlobClient.CanGenerateSasUri)
                    {
                        var sas = latestBlobClient.GenerateSasUri(
                            Azure.Storage.Sas.BlobSasPermissions.Read,
                            DateTimeOffset.UtcNow.AddHours(1));
                        return sas.ToString();
                    }

                    return latestBlobClient.Uri.ToString();
                }

                // Legacy format: agencies/{agencyId}/logo.{ext}
                foreach (var ext in extensions)
                {
                    var blobName = $"agencies/{agencyId}/logo{ext}";
                    var blobClient = container.GetBlobClient(blobName);
                    if ((await blobClient.ExistsAsync()).Value)
                    {
                        if (blobClient.CanGenerateSasUri)
                        {
                            var sas = blobClient.GenerateSasUri(
                                Azure.Storage.Sas.BlobSasPermissions.Read,
                                DateTimeOffset.UtcNow.AddHours(1));
                            return sas.ToString();
                        }

                        return blobClient.Uri.ToString();
                    }
                }

                return null;
            }

            var rootPath = _storageSettings.LocalRootPath;
            if (string.IsNullOrWhiteSpace(rootPath))
            {
                return null;
            }

            // New format (aligned with properties): agencies/{agencyId}/{fileId}.{ext}
            var logoDirectory = Path.Combine(rootPath, logoFolderPrefix.Replace('/', Path.DirectorySeparatorChar));
            if (Directory.Exists(logoDirectory))
            {
                var latestFile = Directory.GetFiles(logoDirectory)
                    .OrderByDescending(path => System.IO.File.GetLastWriteTimeUtc(path))
                    .FirstOrDefault();

                if (!string.IsNullOrWhiteSpace(latestFile))
                {
                    var fileName = Path.GetFileName(latestFile);
                    return $"/uploads/{logoFolderPrefix}{fileName}";
                }
            }

            // Legacy format: agencies/{agencyId}/logo.{ext}
            foreach (var ext in extensions)
            {
                var relativePath = $"agencies/{agencyId}/logo{ext}";
                var fullPath = Path.Combine(rootPath, relativePath.Replace('/', Path.DirectorySeparatorChar));
                if (System.IO.File.Exists(fullPath))
                {
                    return $"/uploads/{relativePath}";
                }
            }

            return null;
        }

        private async Task<HashSet<string>> GetAllowedAgencyIdsAsync(string userId)
        {
            var userAgencies = await _userAgencyService.GetUserAgenciesAsync(userId);
            return userAgencies
                .Select(ua => ua.AgencyId)
                .Where(id => !string.IsNullOrWhiteSpace(id))
                .ToHashSet(StringComparer.Ordinal);
        }

        [HttpPost("{id}/logo")]
        [Authorize]
        public async Task<ActionResult> UploadLogo(string id, IFormFile file)
        {
            _logger.LogInformation($"UploadLogo called for agency {id}");
            
            try
            {
                // Valider le fichier
                if (file == null || file.Length == 0)
                {
                    _logger.LogWarning("No file provided");
                    return BadRequest(new { message = "No file provided" });
                }

                _logger.LogInformation($"File received: {file.FileName}, Size: {file.Length}, ContentType: {file.ContentType}");

                // Valider le type de fichier (images seulement)
                var allowedExtensions = new[] { ".jpg", ".jpeg", ".png", ".gif", ".svg", ".webp" };
                var extension = Path.GetExtension(file.FileName).ToLowerInvariant();
                if (!allowedExtensions.Contains(extension))
                {
                    _logger.LogWarning($"Invalid file type: {extension}");
                    return BadRequest(new { message = "Invalid file type. Only images are allowed." });
                }

                // Valider la taille (max 5MB)
                if (file.Length > 5 * 1024 * 1024)
                {
                    _logger.LogWarning($"File size exceeds limit: {file.Length}");
                    return BadRequest(new { message = "File size exceeds 5MB limit" });
                }

                _logger.LogInformation("File validation passed, proceeding with storage");

                // Sauvegarder le nouveau logo (meme schema que properties: dossier par entite + nom fichier unique)
                var logoFileId = MongoDB.Bson.ObjectId.GenerateNewId().ToString();
                var relativePath = $"agencies/{id}/{logoFileId}{extension}";
                _logger.LogInformation($"Saving file to: {relativePath}");
                
                var logoUrl = await _fileStorage.SaveAsync(
                    relativePath,
                    file.OpenReadStream(),
                    file.ContentType,
                    CancellationToken.None);

                _logger.LogInformation($"File saved successfully, URL: {logoUrl}");

                // Persistance metadata en best-effort uniquement.
                // Le logo doit rester utilisable meme si Mongo refuse certaines operations.
                string? warning = null;
                try
                {
                    var updated = await TryPersistAgencyLogoUrlAsync(id, logoUrl);
                    if (!updated)
                    {
                        warning = "Logo uploaded but agency metadata not updated";
                    }
                }
                catch (Exception persistEx)
                {
                    _logger.LogWarning(persistEx,
                        "Logo uploaded but metadata persistence failed for agency {AgencyId}",
                        id);
                    warning = "Logo uploaded but metadata update failed";
                }

                _logger.LogInformation($"Logo uploaded successfully for agency {id}");

                return Ok(new { logoUrl, warning });
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, $"Error uploading logo for agency {id}: {ex.Message}");
                return StatusCode(StatusCodes.Status500InternalServerError, 
                    new { message = $"Error uploading logo: {ex.Message}", stackTrace = ex.StackTrace });
            }
        }

        /// <summary>
        /// Upload logo for an agency (supports raw bytes for web)
        /// POST /api/agencies/{id}/logo
        /// </summary>
        [HttpPost("{id}/logo-raw")]
        [Authorize]
        public async Task<ActionResult> UploadLogoRaw(string id)
        {
            _logger.LogInformation($"UploadLogoRaw called for agency {id}");
            
            try
            {
                // Lire les bytes du body
                using (var memoryStream = new MemoryStream())
                {
                    await Request.Body.CopyToAsync(memoryStream);
                    var bytes = memoryStream.ToArray();

                    if (bytes.Length == 0)
                    {
                        _logger.LogWarning("No file data provided");
                        return BadRequest(new { message = "No file data provided" });
                    }

                    // Valider la taille (max 5MB)
                    if (bytes.Length > 5 * 1024 * 1024)
                    {
                        _logger.LogWarning($"File size exceeds limit: {bytes.Length}");
                        return BadRequest(new { message = "File size exceeds 5MB limit" });
                    }

                    // Obtenir l'extension du Content-Type
                    var contentType = Request.ContentType ?? "image/jpeg";
                    var extension = contentType.Contains("png") ? ".png" 
                                  : contentType.Contains("gif") ? ".gif"
                                  : contentType.Contains("svg") ? ".svg"
                                  : contentType.Contains("webp") ? ".webp"
                                  : ".jpg";

                    _logger.LogInformation($"File received: Size: {bytes.Length}, ContentType: {contentType}");

                    // Sauvegarder le nouveau logo (meme schema que properties)
                    var logoFileId = MongoDB.Bson.ObjectId.GenerateNewId().ToString();
                    var relativePath = $"agencies/{id}/{logoFileId}{extension}";
                    _logger.LogInformation($"Saving file to: {relativePath}");
                    
                    var logoUrl = await _fileStorage.SaveAsync(
                        relativePath,
                        new MemoryStream(bytes),
                        contentType,
                        CancellationToken.None);

                    _logger.LogInformation($"File saved successfully, URL: {logoUrl}");

                    // Persistance metadata en best-effort uniquement.
                    string? warning = null;
                    try
                    {
                        var updated = await TryPersistAgencyLogoUrlAsync(id, logoUrl);
                        if (!updated)
                        {
                            warning = "Logo uploaded but agency metadata not updated";
                        }
                    }
                    catch (Exception persistEx)
                    {
                        _logger.LogWarning(persistEx,
                            "Logo uploaded (raw) but metadata persistence failed for agency {AgencyId}",
                            id);
                        warning = "Logo uploaded but metadata update failed";
                    }

                    _logger.LogInformation($"Logo uploaded successfully for agency {id}");

                    return Ok(new { logoUrl, warning });
                }
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, $"Error uploading logo for agency {id}: {ex.Message}");
                return StatusCode(StatusCodes.Status500InternalServerError, 
                    new { message = $"Error uploading logo: {ex.Message}", stackTrace = ex.StackTrace });
            }
        }

        /// <summary>
        /// Delete logo for an agency
        /// DELETE /api/agencies/{id}/logo
        /// </summary>
        [HttpDelete("{id}/logo")]
        [Authorize]
        public async Task<IActionResult> DeleteLogo(string id)
        {
            try
            {
                var agency = await _agencyService.GetByIdAsync(id);
                if (agency == null)
                {
                    return NotFound(new { message = "Agency not found" });
                }

                if (string.IsNullOrEmpty(agency.LogoUrl))
                {
                    // Continue: try storage cleanup by convention even if metadata is empty.
                }

                // Supprimer l'URL metadata si presente
                if (!string.IsNullOrWhiteSpace(agency.LogoUrl))
                {
                    await _fileStorage.DeleteByUrlAsync(agency.LogoUrl, CancellationToken.None);
                }

                // Nettoyage best-effort de tous les logos de l'agence (nouveau et legacy format)
                await TryDeleteAllAgencyLogosFromStorageAsync(id);

                // Mettre à jour uniquement le champ logoUrl
                await _agencyService.UpdateLogoUrlAsync(id, null);

                _logger.LogInformation($"Logo deleted successfully for agency {id}");

                return NoContent();
            }
            catch (Exception ex)
            {
                _logger.LogError($"Error deleting logo for agency {id}: {ex.Message}");
                return StatusCode(StatusCodes.Status500InternalServerError,
                    new { message = "Error deleting logo" });
            }
        }

        private async Task TryDeleteAllAgencyLogosFromStorageAsync(string agencyId)
        {
            try
            {
                var folderPrefix = $"agencies/{agencyId}/";

                if (_storageSettings.Provider.Equals("AzureBlob", StringComparison.OrdinalIgnoreCase) &&
                    !string.IsNullOrWhiteSpace(_storageSettings.AzureConnectionString) &&
                    !string.IsNullOrWhiteSpace(_storageSettings.AzureContainer))
                {
                    var container = new BlobContainerClient(
                        _storageSettings.AzureConnectionString,
                        _storageSettings.AzureContainer);

                    await foreach (var blob in container.GetBlobsAsync(prefix: folderPrefix))
                    {
                        await container.DeleteBlobIfExistsAsync(blob.Name);
                    }

                    return;
                }

                var rootPath = _storageSettings.LocalRootPath;
                if (string.IsNullOrWhiteSpace(rootPath))
                {
                    return;
                }

                var directory = Path.Combine(rootPath, folderPrefix.Replace('/', Path.DirectorySeparatorChar));
                if (!Directory.Exists(directory))
                {
                    return;
                }

                foreach (var filePath in Directory.GetFiles(directory))
                {
                    System.IO.File.Delete(filePath);
                }
            }
            catch (Exception ex)
            {
                _logger.LogWarning(ex, "Failed to cleanup all logo files for agency {AgencyId}", agencyId);
            }
        }

        private async Task<bool> TryPersistAgencyLogoUrlAsync(string agencyId, string logoUrl)
        {
            try
            {
                var updated = await _agencyService.UpdateLogoUrlAsync(agencyId, logoUrl);
                if (updated)
                {
                    return true;
                }
            }
            catch (Exception ex)
            {
                _logger.LogWarning(ex,
                    "UpdateLogoUrlAsync failed for agency {AgencyId}; trying full document update fallback.",
                    agencyId);
            }

            // Fallback: full document update in case targeted update is not supported by cluster.
            var agency = await _agencyService.GetByIdAsync(agencyId);
            if (agency == null)
            {
                return false;
            }

            agency.LogoUrl = logoUrl;
            return await _agencyService.UpdateAsync(agencyId, agency);
        }
    }
}
