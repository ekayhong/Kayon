// Contrôleur Contacts
// Gère les opérations CRUD sur les contacts clients

using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Authorization;
using System.Security.Claims;
using Kayon.Api.Services;
using Kayon.Api.Models;
using MongoDB.Bson;

namespace Kayon.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class ContactsController : ControllerBase
{
    private const int MaxPageSize = 50;

    private readonly IContactService _contactService;
    private readonly IUserAgencyService _userAgencyService;
    private readonly ILogger<ContactsController> _logger;

    public ContactsController(IContactService contactService, IUserAgencyService userAgencyService, ILogger<ContactsController> logger)
    {
        _contactService = contactService;
        _userAgencyService = userAgencyService;
        _logger = logger;
    }

    [HttpGet]
    public async Task<ActionResult> GetAll(
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 20,
        [FromQuery] string? search = null,
        [FromQuery] string? contactType = null,
        [FromQuery] string? agencyId = null,
        [FromQuery] double? minPrice = null,
        [FromQuery] double? maxPrice = null,
        [FromQuery] bool compact = false)
    {
        page = Math.Max(1, page);
        pageSize = Math.Clamp(pageSize, 1, MaxPageSize);

        if (!TryParseContactType(contactType, out var parsedContactType))
        {
            return BadRequest(new
            {
                message = $"ContactType valeur invalide ({contactType})",
                validValues = new[] { "Owner", "Buyer", "Tenant", "Seller", "Investor", "Notary", "PropertyManager", "0", "1", "2", "3", "4", "5", "6" }
            });
        }

        agencyId = string.IsNullOrWhiteSpace(agencyId) ? null : agencyId.Trim();

        var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrWhiteSpace(userId))
        {
            return Unauthorized("Utilisateur non authentifié");
        }

        var allowedAgencyIds = (await _userAgencyService.GetUserAgenciesAsync(userId))
            .Select(ua => ua.AgencyId)
            .Where(id => !string.IsNullOrWhiteSpace(id))
            .Distinct(StringComparer.Ordinal)
            .ToList();

        if (!string.IsNullOrEmpty(agencyId) && !allowedAgencyIds.Contains(agencyId, StringComparer.Ordinal))
        {
            return Forbid();
        }

        var result = await _contactService.GetPagedAsync(page, pageSize, search, parsedContactType, agencyId, allowedAgencyIds, minPrice, maxPrice, compact);
        return Ok(result);
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<Contact>> GetById(string id)
    {
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrWhiteSpace(userId))
        {
            return Unauthorized("Utilisateur non authentifié");
        }

        var contact = await _contactService.GetByIdAsync(id);
        if (contact == null) return NotFound();

        if (string.IsNullOrWhiteSpace(contact.AgencyId) || !await _userAgencyService.UserBelongsToAgencyAsync(userId, contact.AgencyId))
        {
            return Forbid();
        }

        return Ok(contact);
    }

    [HttpGet("reserve-reference")]
    public async Task<ActionResult> ReserveReference([FromQuery] string agencyId)
    {
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrWhiteSpace(userId))
        {
            return Unauthorized("Utilisateur non authentifié");
        }

        if (string.IsNullOrWhiteSpace(agencyId))
        {
            return BadRequest(new { message = "agencyId est obligatoire." });
        }

        if (!MongoDB.Bson.ObjectId.TryParse(agencyId, out _))
        {
            return BadRequest(new { message = "agencyId invalide. Format ObjectId attendu." });
        }

        if (!await _userAgencyService.UserBelongsToAgencyAsync(userId, agencyId))
        {
            return Forbid();
        }

        try
        {
            var contactCode = await _contactService.ReserveContactCodeAsync(agencyId);
            return Ok(new { contactCode });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "❌ Error reserving contact reference");
            return BadRequest(new { message = ex.Message, details = ex.InnerException?.Message });
        }
    }

    [HttpGet("preview-reference")]
    public async Task<ActionResult> PreviewReference([FromQuery] string agencyId)
    {
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrWhiteSpace(userId))
        {
            return Unauthorized("Utilisateur non authentifié");
        }

        if (string.IsNullOrWhiteSpace(agencyId))
        {
            return BadRequest(new { message = "agencyId est obligatoire." });
        }

        if (!MongoDB.Bson.ObjectId.TryParse(agencyId, out _))
        {
            return BadRequest(new { message = "agencyId invalide. Format ObjectId attendu." });
        }

        if (!await _userAgencyService.UserBelongsToAgencyAsync(userId, agencyId))
        {
            return Forbid();
        }

        try
        {
            var contactCode = await _contactService.PreviewContactCodeAsync(agencyId);
            return Ok(new { contactCode });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "❌ Error previewing contact reference");
            return BadRequest(new { message = ex.Message, details = ex.InnerException?.Message });
        }
    }

    [HttpPost]
    public async Task<ActionResult<Contact>> Create([FromBody] Contact contact)
    {
        _logger.LogInformation("📥 Received contact creation request");
        _logger.LogInformation($"   ContactCode: {contact.ContactCode ?? "AUTO"}");
        _logger.LogInformation($"   AgencyId: {contact.AgencyId ?? "NULL"}");
        _logger.LogInformation($"   Roles: {string.Join(", ", contact.Roles)}");
        _logger.LogInformation($"   LastName: {contact.LastName}");
        _logger.LogInformation($"   Email: {contact.Email ?? "NULL"}");
        
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrEmpty(userId))
        {
            _logger.LogWarning("❌ User not authenticated");
            return Unauthorized("Utilisateur non authentifié");
        }

        // Validation: AgencyId ne peut pas être null
        if (string.IsNullOrEmpty(contact.AgencyId))
        {
            _logger.LogWarning("❌ AgencyId is required but was null or empty");
            return BadRequest(new { message = "AgencyId est obligatoire. Veuillez sélectionner une agence." });
        }

        // Validation: AgencyId doit être un ObjectId valide
        if (!MongoDB.Bson.ObjectId.TryParse(contact.AgencyId, out _))
        {
            _logger.LogWarning($"❌ Invalid AgencyId format: {contact.AgencyId}");
            return BadRequest(new { message = "AgencyId invalide. Format ObjectId attendu." });
        }

        if (!await _userAgencyService.UserBelongsToAgencyAsync(userId, contact.AgencyId))
        {
            return Forbid();
        }

        contact.CreatedBy = userId;

        try
        {
            var created = await _contactService.CreateAsync(contact);
            _logger.LogInformation($"✅ Contact created with ID: {created.Id}, code: {created.ContactCode}");
            return CreatedAtAction(nameof(GetById), new { id = created.Id }, created);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "❌ Error creating contact");
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpPut("{id}")]
    public async Task<IActionResult> Update(string id, [FromBody] Contact contact)
    {
        _logger.LogInformation($"📥 Received contact update request for ID: {id}");
        _logger.LogInformation($"   AgencyId: {contact.AgencyId ?? "NULL"}");

        if (!ObjectId.TryParse(id, out _))
        {
            _logger.LogWarning("❌ Invalid contact ID format for update: {ContactId}", id);
            return BadRequest(new { message = "Id contact invalide. Format ObjectId attendu." });
        }
        
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrEmpty(userId))
        {
            _logger.LogWarning("❌ User not authenticated");
            return Unauthorized("Utilisateur non authentifié");
        }

        // Validation: AgencyId ne peut pas être null
        if (string.IsNullOrEmpty(contact.AgencyId))
        {
            _logger.LogWarning("❌ AgencyId is required but was null or empty");
            return BadRequest(new { message = "AgencyId est obligatoire. Veuillez sélectionner une agence." });
        }

        // Validation: AgencyId doit être un ObjectId valide
        if (!MongoDB.Bson.ObjectId.TryParse(contact.AgencyId, out _))
        {
            _logger.LogWarning($"❌ Invalid AgencyId format: {contact.AgencyId}");
            return BadRequest(new { message = "AgencyId invalide. Format ObjectId attendu." });
        }

        if (!await _userAgencyService.UserBelongsToAgencyAsync(userId, contact.AgencyId))
        {
            return Forbid();
        }

        var existing = await _contactService.GetByIdAsync(id);
        if (existing == null)
        {
            return NotFound();
        }

        if (string.IsNullOrWhiteSpace(existing.AgencyId) || !await _userAgencyService.UserBelongsToAgencyAsync(userId, existing.AgencyId))
        {
            return Forbid();
        }

        contact.UpdatedBy = userId;
        contact.Id = id;

        try
        {
            var updated = await _contactService.UpdateAsync(id, contact);
            if (!updated)
            {
                _logger.LogWarning($"❌ Contact not found: {id}");
                return NotFound();
            }

            var refreshedContact = await _contactService.GetByIdAsync(id);
            if (refreshedContact is null)
            {
                _logger.LogWarning("❌ Contact updated but could not be reloaded: {ContactId}", id);
                return StatusCode(500, new { message = "Contact mis à jour mais impossible de recharger la ressource." });
            }

            _logger.LogInformation($"✅ Contact updated: {id}");
            return Ok(refreshedContact);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, $"❌ Error updating contact {id}");
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpDelete("{id}")]
    public async Task<IActionResult> Delete(string id)
    {
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrWhiteSpace(userId))
        {
            return Unauthorized("Utilisateur non authentifié");
        }

        var existing = await _contactService.GetByIdAsync(id);
        if (existing == null)
        {
            return NotFound();
        }

        if (string.IsNullOrWhiteSpace(existing.AgencyId) || !await _userAgencyService.UserBelongsToAgencyAsync(userId, existing.AgencyId))
        {
            return Forbid();
        }

        var deleted = await _contactService.DeleteAsync(id);
        if (!deleted) return NotFound();
        return NoContent();
    }

    private static bool TryParseContactType(string? rawValue, out ContactType? parsed)
    {
        parsed = null;

        if (string.IsNullOrWhiteSpace(rawValue))
        {
            return true;
        }

        var normalized = rawValue.Trim();

        if (int.TryParse(normalized, out var index) && Enum.IsDefined(typeof(ContactType), index))
        {
            parsed = (ContactType)index;
            return true;
        }

        var compact = normalized.Replace("_", string.Empty)
                                .Replace("-", string.Empty)
                                .Replace(" ", string.Empty)
                                .ToLowerInvariant();

        parsed = compact switch
        {
            "owner" or "proprietaire" => ContactType.Owner,
            "buyer" or "acheteur" => ContactType.Buyer,
            "tenant" or "locataire" or "loueur" => ContactType.Tenant,
            "seller" or "vendeur" => ContactType.Seller,
            "investor" or "investisseur" => ContactType.Investor,
            "notary" or "notaire" => ContactType.Notary,
            "propertymanager" or "syndic" => ContactType.PropertyManager,
            _ => null
        };

        if (parsed.HasValue)
        {
            return true;
        }

        if (Enum.TryParse<ContactType>(normalized, ignoreCase: true, out var enumValue))
        {
            parsed = enumValue;
            return true;
        }

        return false;
    }
}
