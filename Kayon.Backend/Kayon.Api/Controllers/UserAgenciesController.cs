using Kayon.Api.Models;
using Kayon.Api.Services;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Authorization;
using System.Security.Claims;

namespace Kayon.Api.Controllers
{
    /// <summary>
    /// API controller for managing user-agency associations
    /// Handles the many-to-many relationship between users and agencies
    /// </summary>
    [ApiController]
    [Route("api/[controller]")]
    [Authorize]
    public class UserAgenciesController : ControllerBase
    {
        private readonly IUserAgencyService _userAgencyService;
        private readonly IUserService _userService;
        private readonly IAgencyService _agencyService;
        private readonly ILogger<UserAgenciesController> _logger;

        public UserAgenciesController(
            IUserAgencyService userAgencyService,
            IUserService userService,
            IAgencyService agencyService,
            ILogger<UserAgenciesController> logger)
        {
            _userAgencyService = userAgencyService;
            _userService = userService;
            _agencyService = agencyService;
            _logger = logger;
        }

        /// <summary>
        /// Get all agencies for a user
        /// </summary>
        [HttpGet("user/{userId}")]
        public async Task<ActionResult> GetUserAgencies(string userId)
        {
            var currentUserId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
            if (string.IsNullOrWhiteSpace(currentUserId))
            {
                return Unauthorized("User not authenticated");
            }

            var role = User.FindFirst("role")?.Value ?? User.FindFirst(ClaimTypes.Role)?.Value ?? string.Empty;
            var isSuperAdmin = string.Equals(role, "superadmin", StringComparison.OrdinalIgnoreCase);
            if (!isSuperAdmin && !string.Equals(currentUserId, userId, StringComparison.Ordinal))
            {
                return Forbid();
            }

            _logger.LogInformation($"Getting agencies for user {userId}");
            
            var userAgencies = await _userAgencyService.GetUserAgenciesAsync(userId);
            return Ok(userAgencies);
        }

        /// <summary>
        /// Get all users in an agency with pagination
        /// </summary>
        [HttpGet("agency/{agencyId}")]
        public async Task<ActionResult> GetAgencyUsers(
            string agencyId,
            [FromQuery] int page = 1,
            [FromQuery] int pageSize = 20)
        {
            _logger.LogInformation($"Getting users for agency {agencyId}, page {page}");
            
            // Vérifier que l'agence existe
            var agency = await _agencyService.GetByIdAsync(agencyId);
            if (agency == null)
            {
                _logger.LogWarning($"Agency {agencyId} not found");
                return NotFound(new { message = "Agency not found" });
            }

            // Récupérer les associations paginées
            var result = await _userAgencyService.GetAgencyUsersPagedAsync(agencyId, page, pageSize, null);
            return Ok(result);
        }

        /// <summary>
        /// Add a user to an agency
        /// </summary>
        [HttpPost]
        public async Task<ActionResult<UserAgency>> AddUserToAgency([FromBody] AddUserToAgencyRequest request)
        {
            _logger.LogInformation($"Adding user {request.UserId} to agency {request.AgencyId}");
            
            // Vérifier les permissions - seulement un admin de l'agence peut ajouter des utilisateurs
            var currentUserId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
            if (string.IsNullOrEmpty(currentUserId))
                return Unauthorized("User not authenticated");
            
            var isAdmin = await _userAgencyService.IsAgencyAdminAsync(currentUserId, request.AgencyId);
            
            if (!isAdmin)
            {
                _logger.LogWarning($"User {currentUserId} is not admin of agency {request.AgencyId}");
                return Forbid("Only agency admins can add users");
            }

            if (request.Role == UserRole.Administrator || request.Role == UserRole.SuperAdmin)
            {
                return BadRequest(new { message = "Administrator and SuperAdmin roles cannot be assigned to agency users." });
            }

            // Vérifier que l'utilisateur existe
            var user = await _userService.GetByIdAsync(request.UserId);
            if (user == null)
            {
                _logger.LogWarning($"User {request.UserId} not found");
                return NotFound(new { message = "User not found" });
            }

            // Vérifier que l'agence existe
            var agency = await _agencyService.GetByIdAsync(request.AgencyId);
            if (agency == null)
            {
                _logger.LogWarning($"Agency {request.AgencyId} not found");
                return NotFound(new { message = "Agency not found" });
            }

            try
            {
                var userAgency = await _userAgencyService.AddUserToAgencyAsync(
                    request.UserId,
                    request.AgencyId,
                    request.Role ?? UserRole.Secretary
                );
                
                return CreatedAtAction(nameof(GetAgencyUsers), new { agencyId = request.AgencyId }, userAgency);
            }
            catch (InvalidOperationException ex)
            {
                return BadRequest(new { message = ex.Message });
            }
        }

        /// <summary>
        /// Update a user's role in an agency
        /// </summary>
        [HttpPut("{userId}/{agencyId}/role")]
        public async Task<IActionResult> UpdateUserRole(string userId, string agencyId, [FromBody] UpdateUserRoleRequest request)
        {
            _logger.LogInformation($"Updating role for user {userId} in agency {agencyId}");
            
            // Vérifier les permissions
            var currentUserId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
            if (string.IsNullOrEmpty(currentUserId))
                return Unauthorized("User not authenticated");
            
            var isAdmin = await _userAgencyService.IsAgencyAdminAsync(currentUserId, agencyId);
            
            if (!isAdmin)
            {
                _logger.LogWarning($"User {currentUserId} is not admin of agency {agencyId}");
                return Forbid("Only agency admins can update user roles");
            }

            try
            {
                var targetUser = await _userService.GetByIdAsync(userId);
                if (targetUser.Role == UserRole.Administrator || targetUser.Role == UserRole.SuperAdmin)
                {
                    return BadRequest(new { message = "Administrator and SuperAdmin roles cannot be modified." });
                }
            }
            catch (KeyNotFoundException)
            {
                return NotFound(new { message = "User not found" });
            }

            if (request.Role == UserRole.Administrator || request.Role == UserRole.SuperAdmin)
            {
                return BadRequest(new { message = "Administrator and SuperAdmin roles cannot be assigned to agency users." });
            }

            var updated = await _userAgencyService.UpdateUserRoleInAgencyAsync(userId, agencyId, request.Role);
            
            if (!updated)
            {
                return NotFound(new { message = "User is not part of this agency" });
            }

            return NoContent();
        }

        /// <summary>
        /// Remove a user from an agency (soft delete)
        /// </summary>
        [HttpDelete("{userId}/{agencyId}")]
        public async Task<IActionResult> RemoveUserFromAgency(string userId, string agencyId)
        {
            _logger.LogInformation($"Removing user {userId} from agency {agencyId}");

            // Vérifier les permissions
            var currentUserId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
            if (string.IsNullOrEmpty(currentUserId))
                return Unauthorized("User not authenticated");

            // Blocage suppression de soi-même
            if (currentUserId == userId)
            {
                return Forbid("Vous ne pouvez pas supprimer votre propre compte depuis cette interface.");
            }

            var isAdmin = await _userAgencyService.IsAgencyAdminAsync(currentUserId, agencyId);
            if (!isAdmin)
            {
                return Forbid("Only agency admins can remove users");
            }

            var removed = await _userAgencyService.RemoveUserFromAgencyAsync(userId, agencyId);
            if (!removed)
            {
                return NotFound(new { message = "User is not part of this agency" });
            }

            return NoContent();
        }
    }

    /// <summary>
    /// DTO pour ajouter un utilisateur à une agence
    /// </summary>
    public class AddUserToAgencyRequest
    {
        public string UserId { get; set; } = string.Empty;
        public string AgencyId { get; set; } = string.Empty;
        public UserRole? Role { get; set; }
    }

    /// <summary>
    /// DTO pour mettre à jour le rôle d'un utilisateur
    /// </summary>
    public class UpdateUserRoleRequest
    {
        public UserRole Role { get; set; }
    }

}
