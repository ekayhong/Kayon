using Kayon.Api.Models;
using Kayon.Api.Services;
using Kayon.Api.DTOs;

using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Authorization;
using Microsoft.Extensions.Logging;
using System.IO;

namespace Kayon.Api.Controllers
{
    /// <summary>
    /// API controller for managing users.
    /// </summary>
    [ApiController]
    [Route("api/[controller]")]
    public class UsersController : ControllerBase
    {
        private readonly IUserService _userService;
        private readonly Kayon.Api.Configurations.JwtSettings _jwtSettings;
        private readonly IFileStorage _fileStorage;
        private readonly ILogger<UsersController> _logger;

        public UsersController(
            IUserService userService,
            Microsoft.Extensions.Options.IOptions<Kayon.Api.Configurations.JwtSettings> jwtSettings,
            IFileStorage fileStorage,
            ILogger<UsersController> logger)
        {
            _userService = userService;
            _jwtSettings = jwtSettings.Value;
            _fileStorage = fileStorage;
            _logger = logger;
        }

        [HttpGet]
        public async Task<ActionResult<PagedResult<UserDto>>> GetAll([FromQuery] int page = 1, [FromQuery] int pageSize = 20)
        {
            // Récupération paginée (tous users, pas par agence)
            var allUsers = await _userService.GetAllAsync();
            var totalCount = allUsers.Count();
            var usersPage = allUsers.Skip((page - 1) * pageSize).Take(pageSize).ToList();
            var userDtos = usersPage.Select(u => new Kayon.Api.DTOs.UserDto
            {
                Id = u.Id,
                Email = u.Email,
                FirstName = u.FirstName,
                LastName = u.LastName,
                Role = u.Role.ToString(),
                ProfileImageUrl = u.ProfileImageUrl,
                Phone = u.PhoneNumber,
                IsActive = u.IsActive,
                CreatedAt = u.CreatedAt,
                LastLogin = u.LastLoginAt,
                ThemeMode = u.ThemeMode.ToString(),
                FullName = u.FullName,
                RoleDisplayName = u.RoleDisplayName
            }).ToList();
            var result = new PagedResult<Kayon.Api.DTOs.UserDto>
            {
                Items = userDtos,
                TotalCount = totalCount,
                Page = page,
                PageSize = pageSize
            };
            return Ok(result);
        }

        [HttpGet("{id}")]
        public async Task<ActionResult<User>> GetById(string id)
        {
            var user = await _userService.GetByIdAsync(id);
            if (user == null) return NotFound();
            return Ok(user);
        }

        /// <summary>
        /// Registers a new user (sign up)
        /// </summary>
        [HttpPost]
        public async Task<ActionResult<object>> Post([FromBody] RegisterUserDto dto)
        {
            try
            {
                var user = new User
                {
                    Civility = dto.Civility != null && Enum.TryParse<Civility>(dto.Civility, out var civility) ? civility : Civility.Mr,
                    FirstName = dto.FirstName,
                    LastName = dto.LastName,
                    Email = dto.Email,
                    PhoneNumber = dto.Phone,
                };
                var created = await ((UserService)_userService).CreateUserAsync(user, dto.Password);

                // Générer les tokens comme dans AuthController
                var accessToken = GenerateAccessToken(created);
                var refreshToken = GenerateRefreshToken();
                // Stocker le refreshToken (optionnel, selon ta logique)
                await ((UserService)_userService).SetRefreshTokenAsync(created.Id, refreshToken, DateTime.UtcNow.AddDays(_jwtSettings.RefreshTokenExpirationInDays));

                // Mapper User -> UserDto (copie de la méthode privée d'AuthController)
                var userDto = new Kayon.Api.DTOs.UserDto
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

                var response = new
                {
                    data = new
                    {
                        user = userDto,
                        accessToken,
                        refreshToken
                    }
                };
                return CreatedAtAction(nameof(GetById), new { id = created.Id }, response);
            }
            catch (InvalidOperationException ex)
            {
                return Conflict(new { message = ex.Message });
            }
        }

        // Copie des méthodes privées de génération de token depuis AuthController
        private string GenerateAccessToken(User user)
        {
            var tokenHandler = new System.IdentityModel.Tokens.Jwt.JwtSecurityTokenHandler();
            var key = System.Text.Encoding.UTF8.GetBytes(_jwtSettings.SecretKey);
            var claims = new System.Collections.Generic.List<System.Security.Claims.Claim>
            {
                new(System.Security.Claims.ClaimTypes.NameIdentifier, user.Id),
                new(System.Security.Claims.ClaimTypes.Email, user.Email),
                new(System.Security.Claims.ClaimTypes.Name, user.FullName),
                new(System.Security.Claims.ClaimTypes.Role, user.Role.ToString()),
                new("FirstName", user.FirstName),
                new("LastName", user.LastName)
            };

            var tokenDescriptor = new Microsoft.IdentityModel.Tokens.SecurityTokenDescriptor
            {
                Subject = new System.Security.Claims.ClaimsIdentity(claims),
                Expires = System.DateTime.UtcNow.AddMinutes(_jwtSettings.ExpirationInMinutes),
                Issuer = _jwtSettings.Issuer,
                Audience = _jwtSettings.Audience,
                SigningCredentials = new Microsoft.IdentityModel.Tokens.SigningCredentials(
                    new Microsoft.IdentityModel.Tokens.SymmetricSecurityKey(key),
                    Microsoft.IdentityModel.Tokens.SecurityAlgorithms.HmacSha256Signature)
            };
            var token = tokenHandler.CreateToken(tokenDescriptor);
            return tokenHandler.WriteToken(token);
        }

        private string GenerateRefreshToken()
        {
            var randomBytes = new byte[32];
            using var rng = System.Security.Cryptography.RandomNumberGenerator.Create();
            rng.GetBytes(randomBytes);
            return System.Convert.ToBase64String(randomBytes);
        }

        /// <summary>
        /// Export des données personnelles de l'utilisateur connecté
        /// Conforme au RGPD Article 15 - Droit d'accès aux données
        /// </summary>
        [Authorize]
        [HttpGet("data-export")]
        public async Task<IActionResult> ExportPersonalData()
        {
            try
            {
                var userId = GetCurrentUserId();
                if (string.IsNullOrEmpty(userId))
                    return Unauthorized(new { message = "Utilisateur non authentifié" });

                var user = await _userService.GetByIdAsync(userId);
                if (user == null)
                    return NotFound(new { message = "Utilisateur non trouvé" });

                // Créer l'export structuré
                var exportData = new UserDataExportDto
                {
                    Metadata = new UserDataExportDto.ExportMetadata
                    {
                        ExportedAt = DateTime.UtcNow,
                        ExportedBy = "User Self-Service",
                        Version = "1.0",
                        DataProtectionBasis = "RGPD Article 15 (Droit d'accès)"
                    },
                    User = new UserDataExportDto.UserPersonalData
                    {
                        Id = user.Id,
                        Email = user.Email,
                        FirstName = user.FirstName,
                        LastName = user.LastName,
                        Civility = user.Civility.ToString(),
                        PhoneNumber = user.PhoneNumber ?? "N/A",
                        Role = user.Role.ToString(),
                        ThemeMode = user.ThemeMode.ToString(),
                        ProfileImageUrl = user.ProfileImageUrl ?? "N/A",
                        IsActive = user.IsActive,
                        CreatedAt = user.CreatedAt,
                        LastLoginAt = user.LastLoginAt
                    },
                    Activity = new UserDataExportDto.ActivityLog
                    {
                        LastLoginAt = user.LastLoginAt,
                        CreatedAt = user.CreatedAt,
                        PropertyCount = 0,  // À calculer depuis PropertyService
                        ContactCount = 0     // À calculer depuis ContactService
                    }
                };

                // Générer le JSON
                var json = System.Text.Json.JsonSerializer.Serialize(
                    exportData,
                    new System.Text.Json.JsonSerializerOptions
                    {
                        WriteIndented = true,
                        PropertyNameCaseInsensitive = false
                    }
                );

                // Retourner comme fichier téléchargeable
                var fileName = $"kayon_data_{user.Id}_{DateTime.Now:yyyyMMdd_HHmmss}.json";
                return File(
                    System.Text.Encoding.UTF8.GetBytes(json),
                    "application/json",
                    fileName
                );
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { message = "Erreur lors de l'export des données", error = ex.Message });
            }
        }

        /// <summary>
        /// Demander la suppression du compte utilisateur
        /// Conforme au RGPD Article 17 - Droit à l'effacement
        /// Soft delete avec période de rétractation de 30 jours
        /// </summary>
        [Authorize]
        [HttpDelete("account/delete")]
        public async Task<IActionResult> RequestAccountDeletion([FromBody] AccountDeletionRequestDto request)
        {
            try
            {
                var userId = GetCurrentUserId();
                if (string.IsNullOrEmpty(userId))
                    return Unauthorized(new { message = "Utilisateur non authentifié" });

                if (!request.ConfirmPermanentDeletion)
                    return BadRequest(new { message = "Vous devez confirmer la suppression définitive du compte" });

                var user = await _userService.GetByIdAsync(userId);
                if (user == null)
                    return NotFound(new { message = "Utilisateur non trouvé" });

                if (user.Role == UserRole.Administrator)
                    return BadRequest(new { message = "Les comptes administrateur ne peuvent pas être supprimés" });

                // Marquer pour suppression (soft delete)
                user.IsDeleted = true;
                user.DeletionRequestedAt = DateTime.UtcNow;
                user.DeletionScheduledFor = DateTime.UtcNow.AddDays(30);  // Période de rétractation: 30 jours
                user.DeletionReason = request.Reason ?? "Suppression demandée par l'utilisateur";
                user.IsActive = false;  // Désactiver immédiatement

                var updated = await _userService.UpdateAsync(userId, user);
                if (!updated)
                    return StatusCode(500, new { message = "Impossible de mettre à jour le compte" });

                return Ok(new AccountDeletionResponseDto
                {
                    Success = true,
                    Message = "Votre compte a été marqué pour suppression",
                    ScheduledDeletionDate = user.DeletionScheduledFor.Value,
                    DaysUntilDeletion = 30,
                    Note = "Vous avez 30 jours pour restaurer votre compte avant suppression définitive. Après cette période, toutes vos données seront effacées de manière irréversible."
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { message = "Erreur lors de la suppression du compte", error = ex.Message });
            }
        }

        /// <summary>
        /// Restaurer un compte démarqué pour suppression
        /// Conforme au RGPD Article 16-17 - Droit de rectification/effacement
        /// Disponible uniquement dans les 30 jours suivant la demande de suppression
        /// </summary>
        [Authorize]
        [HttpPost("account/restore")]
        public async Task<IActionResult> RestoreAccount([FromBody] AccountRestorationRequestDto request)
        {
            try
            {
                var userId = GetCurrentUserId();
                if (string.IsNullOrEmpty(userId))
                    return Unauthorized(new { message = "Utilisateur non authentifié" });

                var user = await _userService.GetByIdAsync(userId);
                if (user == null)
                    return NotFound(new { message = "Utilisateur non trouvé" });

                if (!user.IsDeleted)
                    return BadRequest(new { message = "Ce compte n'a pas été marqué pour suppression" });

                if (!user.CanBeRestored)
                    return BadRequest(new { 
                        message = "La période de rétractation a expiré. Votre compte a été définitivement supprimé.",
                        daysUntilDeletion = 0
                    });

                // Restaurer le compte
                user.IsDeleted = false;
                user.DeletionRequestedAt = null;
                user.DeletionScheduledFor = null;
                user.IsActive = true;

                var updated = await _userService.UpdateAsync(userId, user);
                if (!updated)
                    return StatusCode(500, new { message = "Impossible de restaurer le compte" });

                return Ok(new AccountRestorationResponseDto
                {
                    Success = true,
                    Message = "Votre compte a été restauré avec succès",
                    UserId = userId,
                    RestoredAt = DateTime.UtcNow
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new { message = "Erreur lors de la restauration du compte", error = ex.Message });
            }
        }

        /// <summary>
        /// Récupère l'ID de l'utilisateur actuellement connecté à partir du JWT
        /// Utilise le claim ClaimTypes.NameIdentifier du token JWT
        /// </summary>
        private string? GetCurrentUserId()
        {
            var claim = User.FindFirst(System.Security.Claims.ClaimTypes.NameIdentifier);
            return claim?.Value;
        }

        [HttpPut("{id}")]
        public async Task<IActionResult> Update(string id, [FromBody] UpdateUserRequestDto dto)
        {
            User user;
            try
            {
                user = await _userService.GetByIdAsync(id);
            }
            catch (KeyNotFoundException)
            {
                return NotFound();
            }

            if (!string.IsNullOrWhiteSpace(dto.Civility) &&
                Enum.TryParse<Civility>(dto.Civility, true, out var civility))
            {
                user.Civility = civility;
            }

            if (!string.IsNullOrWhiteSpace(dto.FirstName))
                user.FirstName = dto.FirstName;

            if (!string.IsNullOrWhiteSpace(dto.LastName))
                user.LastName = dto.LastName;

            if (!string.IsNullOrWhiteSpace(dto.Email))
                user.Email = dto.Email;

            if (dto.PhoneNumber != null)
                user.PhoneNumber = dto.PhoneNumber;

            if (!string.IsNullOrWhiteSpace(dto.Role) &&
                Enum.TryParse<UserRole>(dto.Role, true, out var role))
            {
                if (role == UserRole.Administrator)
                {
                    return BadRequest(new { message = "Administrator role can only be assigned at agency creation." });
                }
                if (user.Role == UserRole.Administrator && role != user.Role)
                {
                    return BadRequest(new { message = "Administrator role cannot be modified." });
                }
                user.Role = role;
            }

            if (dto.IsActive.HasValue)
            {
                if (!dto.IsActive.Value && user.Role == UserRole.Administrator)
                {
                    return BadRequest(new { message = "Administrator account cannot be deactivated." });
                }
                user.IsActive = dto.IsActive.Value;
            }

            var updated = await _userService.UpdateAsync(id, user);
            if (!updated) return NotFound();
            return NoContent();
        }

        [HttpDelete("{id}")]
        public async Task<IActionResult> Delete(string id)
        {
            var deleted = await _userService.DeleteAsync(id);
            if (!deleted) return NotFound();
            return NoContent();
        }

        /// <summary>
        /// Upload profile image for a user
        /// </summary>
        /// <param name="id">User ID</param>
        /// <param name="file">Image file to upload</param>
        /// <response code="200">Profile image uploaded successfully</response>
        /// <response code="400">Invalid file or parameters</response>
        /// <response code="404">User not found</response>
        [HttpPost("{id}/profile-image")]
        [Authorize]
        [RequestSizeLimit(5_000_000)] // 5MB max
        [Consumes("multipart/form-data")]
        public async Task<ActionResult> UploadProfileImage(string id, IFormFile file)
        {
            _logger.LogInformation($"UploadProfileImage called for user {id}");

            try
            {
                // Verify user exists
                var user = await _userService.GetByIdAsync(id);
                if (user == null)
                {
                    _logger.LogWarning($"User {id} not found");
                    return NotFound(new { message = "User not found" });
                }

                // Validate file
                if (file == null || file.Length == 0)
                {
                    _logger.LogWarning("No file provided");
                    return BadRequest(new { message = "No file provided" });
                }

                _logger.LogInformation($"File received: {file.FileName}, Size: {file.Length}, ContentType: {file.ContentType}");

                // Validate file type (images only)
                var allowedExtensions = new[] { ".jpg", ".jpeg", ".png", ".gif", ".webp" };
                var extension = Path.GetExtension(file.FileName).ToLowerInvariant();
                if (!allowedExtensions.Contains(extension))
                {
                    _logger.LogWarning($"Invalid file type: {extension}");
                    return BadRequest(new { message = "Invalid file type. Only images are allowed." });
                }

                // Validate file size (max 5MB)
                if (file.Length > 5 * 1024 * 1024)
                {
                    _logger.LogWarning($"File size exceeds limit: {file.Length}");
                    return BadRequest(new { message = "File size exceeds 5MB limit" });
                }

                _logger.LogInformation("File validation passed, proceeding with storage");

                // Delete old profile image if exists
                if (!string.IsNullOrEmpty(user.ProfileImageUrl))
                {
                    try
                    {
                        _logger.LogInformation($"Deleting old profile image: {user.ProfileImageUrl}");
                        await _fileStorage.DeleteByUrlAsync(user.ProfileImageUrl, CancellationToken.None);
                    }
                    catch (Exception ex)
                    {
                        _logger.LogWarning($"Failed to delete old profile image: {ex.Message}");
                    }
                }

                // Save new profile image
                var relativePath = $"users/{id}/profile{extension}";
                _logger.LogInformation($"Saving file to: {relativePath}");

                var profileImageUrl = await _fileStorage.SaveAsync(
                    relativePath,
                    file.OpenReadStream(),
                    file.ContentType,
                    CancellationToken.None);

                _logger.LogInformation($"File saved successfully, URL: {profileImageUrl}");

                // Update only the ProfileImageUrl field
                await _userService.UpdateProfileImageUrlAsync(id, profileImageUrl);

                _logger.LogInformation($"Profile image uploaded successfully for user {id}");

                return Ok(new { profileImageUrl });
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, $"Error uploading profile image for user {id}: {ex.Message}");
                return StatusCode(StatusCodes.Status500InternalServerError,
                    new { message = $"Error uploading profile image: {ex.Message}" });
            }
        }

        /// <summary>
        /// Delete profile image for a user
        /// </summary>
        /// <param name="id">User ID</param>
        /// <response code="204">Profile image deleted successfully</response>
        /// <response code="404">User not found or no profile image</response>
        [HttpDelete("{id}/profile-image")]
        [Authorize]
        public async Task<ActionResult> DeleteProfileImage(string id)
        {
            _logger.LogInformation($"DeleteProfileImage called for user {id}");

            try
            {
                var user = await _userService.GetByIdAsync(id);
                if (user == null)
                {
                    _logger.LogWarning($"User {id} not found");
                    return NotFound(new { message = "User not found" });
                }

                if (string.IsNullOrEmpty(user.ProfileImageUrl))
                {
                    _logger.LogWarning($"User {id} has no profile image");
                    return NotFound(new { message = "No profile image to delete" });
                }

                // Delete file from storage
                try
                {
                    _logger.LogInformation($"Deleting profile image: {user.ProfileImageUrl}");
                    await _fileStorage.DeleteByUrlAsync(user.ProfileImageUrl, CancellationToken.None);
                }
                catch (Exception ex)
                {
                    _logger.LogWarning($"Failed to delete profile image file: {ex.Message}");
                }

                // Update user to remove ProfileImageUrl
                await _userService.UpdateProfileImageUrlAsync(id, null);

                _logger.LogInformation($"Profile image deleted successfully for user {id}");

                return NoContent();
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, $"Error deleting profile image for user {id}: {ex.Message}");
                return StatusCode(StatusCodes.Status500InternalServerError,
                    new { message = $"Error deleting profile image: {ex.Message}" });
            }
        }
    }
}
