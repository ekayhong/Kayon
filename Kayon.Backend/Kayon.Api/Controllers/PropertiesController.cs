// Contrôleur Properties
// Gère les opérations CRUD sur les propriétés immobilières

using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Authorization;
using System.Security.Claims;
using System.Linq;
using Kayon.Api.Services;
using Kayon.Api.Models;
using MongoDB.Bson;

namespace Kayon.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class PropertiesController : ControllerBase
{
    private const int MaxPageSize = 50;

    private readonly IPropertyService _propertyService;
    private readonly IUserAgencyService _userAgencyService;
    private readonly ILogger<PropertiesController> _logger;

    public PropertiesController(
        IPropertyService propertyService,
        IUserAgencyService userAgencyService,
        ILogger<PropertiesController> logger)
    {
        _propertyService = propertyService;
        _userAgencyService = userAgencyService;
        _logger = logger;
    }

    [HttpGet]
    public async Task<ActionResult> GetAll(
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 20,
        [FromQuery] string? search = null,
        [FromQuery] PropertyStatus? status = null,
        [FromQuery] string? transactionType = null,
        [FromQuery] string? agencyId = null,
        [FromQuery] bool apartment = false,
        [FromQuery] bool house = false,
        [FromQuery] bool land = false,
        [FromQuery] bool commercial = false,
        [FromQuery] bool parking = false,
        [FromQuery] bool building = false,
        [FromQuery] bool office = false,
        [FromQuery] bool other = false,
        [FromQuery] bool compact = false)
    {
        page = Math.Max(1, page);
        pageSize = Math.Clamp(pageSize, 1, MaxPageSize);

        if (!TryParseTransactionType(transactionType, out var parsedTransactionType))
        {
            return BadRequest(new
            {
                message = $"TransactionType valeur invalide ({transactionType})",
                validValues = new[] { "Sale", "Rental", "LifeAnnuity", "BareOwnership", "UsufructSale", "0", "1", "2", "3", "4" }
            });
        }

        var selectedPropertyTypes = new List<string>();
        if (apartment) selectedPropertyTypes.Add(nameof(PropertyType.Apartment));
        if (house) selectedPropertyTypes.Add(nameof(PropertyType.House));
        if (land) selectedPropertyTypes.Add(nameof(PropertyType.Land));
        if (commercial) selectedPropertyTypes.Add(nameof(PropertyType.Commercial));
        if (parking) selectedPropertyTypes.Add(nameof(PropertyType.Parking));
        if (building) selectedPropertyTypes.Add(nameof(PropertyType.Building));
        if (office) selectedPropertyTypes.Add(nameof(PropertyType.Office));
        if (other) selectedPropertyTypes.Add(nameof(PropertyType.Other));

        _logger.LogInformation(
            "Properties listing requested | page={Page} pageSize={PageSize} search={Search} status={Status} transactionType={TransactionType} agencyId={AgencyId} propertyTypes={PropertyTypes}",
            page,
            pageSize,
            search,
            status,
            parsedTransactionType,
            agencyId,
            selectedPropertyTypes.Count == 0 ? "[]" : string.Join(",", selectedPropertyTypes));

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

        var result = await _propertyService.GetPagedAsync(
            page,
            pageSize,
            search,
            status,
            parsedTransactionType,
            agencyId,
            allowedAgencyIds,
            apartment,
            house,
            land,
            commercial,
            parking,
            building,
            office,
            other,
            compact);
        _logger.LogInformation(
            "Properties listing paged response | page={Page} pageSize={PageSize} returnedItems={ReturnedItems} totalCount={TotalCount}",
            page,
            pageSize,
            result.Items.Count(),
            result.TotalCount);
        return Ok(result);
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<Property>> GetById(string id)
    {
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrWhiteSpace(userId))
        {
            return Unauthorized("Utilisateur non authentifié");
        }

        var property = await _propertyService.GetByIdAsync(id);
        if (property == null) return NotFound();

        if (string.IsNullOrWhiteSpace(property.AgencyId) || !await _userAgencyService.UserBelongsToAgencyAsync(userId, property.AgencyId))
        {
            return Forbid();
        }

        return Ok(property);
    }

    [HttpGet("{id}/potential-prospects")]
    public async Task<ActionResult> GetPotentialProspects(string id)
    {
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrWhiteSpace(userId))
        {
            return Unauthorized("Utilisateur non authentifié");
        }

        var property = await _propertyService.GetByIdAsync(id);
        if (property == null)
        {
            return NotFound();
        }

        if (string.IsNullOrWhiteSpace(property.AgencyId) || !await _userAgencyService.UserBelongsToAgencyAsync(userId, property.AgencyId))
        {
            return Forbid();
        }

        var prospects = await _propertyService.GetPotentialProspectsAsync(id);
        var strictCount = prospects.Count(match => match.IsStrictMatch);
        var nonStrictCount = prospects.Count - strictCount;

        return Ok(new
        {
            items = prospects.Select(match => new
            {
                contact = match.Contact,
                isStrictMatch = match.IsStrictMatch,
                score = match.Score,
                warnings = match.Warnings
            }),
            totalCount = prospects.Count,
            strictCount,
            nonStrictCount
        });
    }

    [HttpGet("reserve-reference")]
    public async Task<ActionResult> ReserveReference(
        [FromQuery] string agencyId,
        [FromQuery] PropertyType propertyType,
        [FromQuery] TransactionType transactionType)
    {
        if (string.IsNullOrWhiteSpace(agencyId))
        {
            return BadRequest(new { message = "agencyId est obligatoire." });
        }

        if (!ObjectId.TryParse(agencyId, out _))
        {
            return BadRequest(new { message = "agencyId invalide. Format ObjectId attendu." });
        }

        try
        {
            var propertyCode = await _propertyService.ReservePropertyCodeAsync(agencyId, propertyType, transactionType);
            return Ok(new { propertyCode });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "❌ Error reserving property reference");
            return BadRequest(new { message = ex.Message, details = ex.InnerException?.Message });
        }
    }

    [HttpGet("preview-reference")]
    public async Task<ActionResult> PreviewReference(
        [FromQuery] string agencyId,
        [FromQuery] PropertyType propertyType,
        [FromQuery] TransactionType transactionType)
    {
        if (string.IsNullOrWhiteSpace(agencyId))
        {
            return BadRequest(new { message = "agencyId est obligatoire." });
        }

        if (!ObjectId.TryParse(agencyId, out _))
        {
            return BadRequest(new { message = "agencyId invalide. Format ObjectId attendu." });
        }

        try
        {
            var propertyCode = await _propertyService.PreviewPropertyCodeAsync(agencyId, propertyType, transactionType);
            return Ok(new { propertyCode });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "❌ Error previewing property reference");
            return BadRequest(new { message = ex.Message, details = ex.InnerException?.Message });
        }
    }

    [HttpPost]
    public async Task<ActionResult<Property>> Create([FromBody] Property property)
    {
        _logger.LogInformation("📥 Received property creation request");
        _logger.LogInformation($"   PropertyType: {property.PropertyType}");
        _logger.LogInformation($"   TransactionType: {property.TransactionType}");
        _logger.LogInformation($"   Title: {property.Title}");
        _logger.LogInformation($"   AgencyId: {property.AgencyId ?? "NULL"}");
        
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrEmpty(userId))
        {
            _logger.LogWarning("❌ User not authenticated");
            return Unauthorized("Utilisateur non authentifié");
        }

        if (!ObjectId.TryParse(userId, out _))
        {
            _logger.LogWarning($"❌ Invalid user ID: {userId}");
            return BadRequest("Utilisateur invalide");
        }

        // Validation: AgencyId ne peut pas être null
        if (string.IsNullOrEmpty(property.AgencyId))
        {
            _logger.LogWarning("❌ AgencyId is required but was null or empty");
            return BadRequest(new { message = "AgencyId est obligatoire. Veuillez sélectionner une agence." });
        }

        // Validation: AgencyId doit être un ObjectId valide
        if (!ObjectId.TryParse(property.AgencyId, out _))
        {
            _logger.LogWarning($"❌ Invalid AgencyId format: {property.AgencyId}");
            return BadRequest(new { message = "AgencyId invalide. Format ObjectId attendu." });
        }

        // Règle métier: les étiquettes énergie F/G déclenchent l'interdiction de louer.
        property.InterdictionLouer = IsRentalBanEnergyLabel(property.EnergyLabel);

        property.CreatedBy = userId;
        property.NegotiatorUserId = userId;

        try
        {
            var created = await _propertyService.CreateAsync(property);
            _logger.LogInformation($"✅ Property created with ID: {created.Id}");
            return CreatedAtAction(nameof(GetById), new { id = created.Id }, created);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "❌ Error creating property");
            return BadRequest(new { message = ex.Message, details = ex.InnerException?.Message });
        }
    }

    [HttpPut("{id}")]
    public async Task<IActionResult> Update(string id, [FromBody] Property property)
    {
        _logger.LogInformation($"📥 Received property update request for ID: {id}");
        _logger.LogInformation($"   AgencyId: {property.AgencyId ?? "NULL"}");
        
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrEmpty(userId))
        {
            _logger.LogWarning("❌ User not authenticated");
            return Unauthorized("Utilisateur non authentifié");
        }

        if (!ObjectId.TryParse(userId, out _))
        {
            _logger.LogWarning($"❌ Invalid user ID: {userId}");
            return BadRequest("Utilisateur invalide");
        }

        // Validation: AgencyId ne peut pas être null
        if (string.IsNullOrEmpty(property.AgencyId))
        {
            _logger.LogWarning("❌ AgencyId is required but was null or empty");
            return BadRequest(new { message = "AgencyId est obligatoire. Veuillez sélectionner une agence." });
        }

        // Validation: AgencyId doit être un ObjectId valide
        if (!ObjectId.TryParse(property.AgencyId, out _))
        {
            _logger.LogWarning($"❌ Invalid AgencyId format: {property.AgencyId}");
            return BadRequest(new { message = "AgencyId invalide. Format ObjectId attendu." });
        }

        // Règle métier: les étiquettes énergie F/G déclenchent l'interdiction de louer.
        property.InterdictionLouer = IsRentalBanEnergyLabel(property.EnergyLabel);

        property.UpdatedBy = userId;

        try
        {
            var updated = await _propertyService.UpdateAsync(id, property);
            if (!updated)
            {
                _logger.LogWarning($"❌ Property not found: {id}");
                return NotFound();
            }
            _logger.LogInformation($"✅ Property updated: {id}");
            return NoContent();
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, $"❌ Error updating property {id}");
            return BadRequest(new { message = ex.Message, details = ex.InnerException?.Message });
        }
    }

    [HttpDelete("{id}")]
    public async Task<IActionResult> Delete(string id)
    {
        var deleted = await _propertyService.DeleteAsync(id);
        if (!deleted) return NotFound();
        return NoContent();
    }

    private static bool IsRentalBanEnergyLabel(string? energyLabel)
    {
        var normalized = energyLabel?.Trim().ToUpperInvariant();
        return normalized is "F" or "G";
    }

    private static bool TryParseTransactionType(string? rawValue, out TransactionType? parsed)
    {
        parsed = null;

        if (string.IsNullOrWhiteSpace(rawValue))
        {
            return true;
        }

        var normalized = rawValue.Trim();

        // Support des valeurs numériques (0=Sale, 1=Rental, 2=LifeAnnuity, 3=BareOwnership, 4=UsufructSale)
        if (int.TryParse(normalized, out var index) && Enum.IsDefined(typeof(TransactionType), index))
        {
            parsed = (TransactionType)index;
            return true;
        }

        // Normalisation: suppression des séparateurs et conversion en minuscules
        var compact = normalized.Replace("_", string.Empty)
                                .Replace("-", string.Empty)
                                .Replace(" ", string.Empty)
                                .ToLowerInvariant();

        // Mapping des différentes formes acceptées
        parsed = compact switch
        {
            "sale" => TransactionType.Sale,
            "rental" or "rent" => TransactionType.Rental,
            "lifeannuity" => TransactionType.LifeAnnuity,
            "bareownership" => TransactionType.BareOwnership,
            "usufructsale" or "usufruct" => TransactionType.UsufructSale,
            _ => null
        };

        if (parsed.HasValue)
        {
            return true;
        }

        // Tentative de parsing standard en dernier recours
        if (Enum.TryParse<TransactionType>(normalized, ignoreCase: true, out var enumValue))
        {
            parsed = enumValue;
            return true;
        }

        return false;
    }
}
