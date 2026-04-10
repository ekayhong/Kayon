using System.Security.Claims;
using Kayon.Api.Models;
using Kayon.Api.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using MongoDB.Bson;

namespace Kayon.Api.Controllers;

[ApiController]
[Route("api/user-table-preferences")]
[Route("user-table-preferences")]
[Authorize]
public class UserTablePreferencesController : ControllerBase
{
    private readonly IUserTablePreferenceService _service;

    public UserTablePreferencesController(IUserTablePreferenceService service)
    {
        _service = service;
    }

    [HttpGet("{scope}")]
    public async Task<ActionResult> GetByScope(
        string scope,
        [FromQuery] string? agencyId = null)
    {
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrWhiteSpace(userId))
        {
            return Unauthorized("Utilisateur non authentifie");
        }

        if (string.IsNullOrWhiteSpace(scope))
        {
            return BadRequest("Le scope est requis.");
        }

        var preference = await _service.GetAsync(userId, scope, agencyId);
        if (preference == null)
        {
            return Ok(new
            {
                scope,
                agencyId,
                payload = (object?)null,
                updatedAtUtc = (DateTime?)null
            });
        }

        return Ok(new
        {
            scope = preference.Scope,
            agencyId = preference.AgencyId,
            payload = BsonTypeMapper.MapToDotNetValue(preference.Payload),
            updatedAtUtc = preference.UpdatedAtUtc
        });
    }

    [HttpPut("{scope}")]
    public async Task<ActionResult> UpsertByScope(
        string scope,
        [FromBody] UpsertUserTablePreferenceRequest request)
    {
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrWhiteSpace(userId))
        {
            return Unauthorized("Utilisateur non authentifie");
        }

        if (string.IsNullOrWhiteSpace(scope))
        {
            return BadRequest("Le scope est requis.");
        }

        if (request.Payload.ValueKind != System.Text.Json.JsonValueKind.Object)
        {
            return BadRequest("Le payload doit etre un objet JSON.");
        }

        BsonDocument payload;
        try
        {
            payload = BsonDocument.Parse(request.Payload.GetRawText());
        }
        catch
        {
            return BadRequest("Payload invalide.");
        }

        UserTablePreference updated;
        try
        {
            updated = await _service.UpsertAsync(
                userId,
                scope,
                request.AgencyId,
                payload,
                request.ClientUpdatedAtUtc);
        }
        catch (UserTablePreferenceConcurrencyException ex)
        {
            return Conflict(new
            {
                message = "Preference update conflict.",
                scope = ex.CurrentPreference.Scope,
                agencyId = ex.CurrentPreference.AgencyId,
                payload = BsonTypeMapper.MapToDotNetValue(ex.CurrentPreference.Payload),
                updatedAtUtc = ex.CurrentPreference.UpdatedAtUtc
            });
        }

        return Ok(new
        {
            scope = updated.Scope,
            agencyId = updated.AgencyId,
            payload = BsonTypeMapper.MapToDotNetValue(updated.Payload),
            updatedAtUtc = updated.UpdatedAtUtc
        });
    }

    [HttpDelete("{scope}")]
    public async Task<ActionResult> DeleteByScope(
        string scope,
        [FromQuery] string? agencyId = null)
    {
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrWhiteSpace(userId))
        {
            return Unauthorized("Utilisateur non authentifie");
        }

        if (string.IsNullOrWhiteSpace(scope))
        {
            return BadRequest("Le scope est requis.");
        }

        var deleted = await _service.DeleteAsync(userId, scope, agencyId);
        if (!deleted)
        {
            return NotFound();
        }

        return NoContent();
    }
}
