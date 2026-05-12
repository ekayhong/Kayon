using System;
using System.Linq;
using System.Security.Claims;
using System.Threading;
using System.Threading.Tasks;
using Kayon.Api.DTOs;
using Kayon.Api.Models;
using Kayon.Api.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using MongoDB.Bson;

namespace Kayon.Api.Controllers;

/// <summary>
/// Gestion des medias d'un bien (photo/video).
/// Routes RESTful imbriquées : /api/properties/{propertyId}/media
/// </summary>
[ApiController]
[Route("api/properties/{propertyId}/media")]
[Authorize]
public class MediaController : ControllerBase
{
    private readonly IMediaService _mediaService;
    private readonly IPropertyService _propertyService;
    private readonly IUserAgencyService _userAgencyService;
    private readonly IImageOptimizationService _imageOptimizationService;

    public MediaController(
        IMediaService mediaService,
        IPropertyService propertyService,
        IUserAgencyService userAgencyService,
        IImageOptimizationService imageOptimizationService)
    {
        _mediaService = mediaService;
        _propertyService = propertyService;
        _userAgencyService = userAgencyService;
        _imageOptimizationService = imageOptimizationService;
    }

    /// <summary>
    /// Liste les medias d'un bien.
    /// </summary>
    /// <param name="propertyId">Identifiant du bien (depuis l'URL).</param>
    /// <param name="cancellationToken">Token d'annulation.</param>
    /// <response code="200">Liste des medias.</response>
    /// <response code="401">Non authentifie.</response>
    /// <response code="403">Acces interdit.</response>
    /// <response code="404">Bien introuvable.</response>
    [HttpGet]
    public async Task<ActionResult> List(string propertyId, CancellationToken cancellationToken)
    {
        if (string.IsNullOrWhiteSpace(propertyId)) return BadRequest("propertyId requis");

        var userId = GetUserId();
        if (userId == null) return Unauthorized();

        var property = await _propertyService.GetByIdAsync(propertyId);
        if (property == null) return NotFound();

        if (!await CanAccessPropertyAsync(userId, property)) return Forbid();

        var medias = await _mediaService.ListAsync(propertyId, cancellationToken);
        var result = medias.Select((m, index) => new MediaDto
        {
            Id = m.Id,
            Url = m.Url,
            Type = m.Type.ToString(),
            Description = m.Description,
            Order = index
        }).ToList();

        return Ok(result);
    }

    /// <summary>
    /// Ajoute un ou plusieurs medias (photos/videos) a un bien.
    /// Supporte l'upload multiple. Les photos sont automatiquement optimisées.
    /// </summary>
    /// <param name="propertyId">Identifiant du bien (depuis l'URL).</param>
    /// <param name="files">Fichiers a uploader (max 20).</param>
    /// <param name="type">Type du media: photo|video (optionnel, par défaut: photo).</param>
    /// <param name="descriptions">Liste de descriptions pour chaque fichier (optionnel, même ordre que files).</param>
    /// <param name="cancellationToken">Token d'annulation.</param>
    /// <response code="200">Medias crees.</response>
    /// <response code="400">Parametres invalides.</response>
    /// <response code="401">Non authentifie.</response>
    /// <response code="403">Acces interdit.</response>
    /// <response code="404">Bien introuvable.</response>
    [HttpPost]
    [RequestSizeLimit(50_000_000)] // 50MB pour uploads multiples
    [Consumes("multipart/form-data")]
    public async Task<ActionResult> Add(
        string propertyId,
        [FromForm] List<IFormFile> files,
        [FromForm] string? type,
        [FromForm] List<string>? descriptions,
        CancellationToken cancellationToken)
    {
        if (string.IsNullOrWhiteSpace(propertyId)) return BadRequest("propertyId requis");
        if (files == null || files.Count == 0)
            return BadRequest("Aucun fichier fourni");

        if (files.Count > 20)
            return BadRequest("Maximum 20 fichiers par upload");

        var userId = GetUserId();
        if (userId == null) return Unauthorized();

        var property = await _propertyService.GetByIdAsync(propertyId);
        if (property == null) return NotFound();
        if (!await CanAccessPropertyAsync(userId, property)) return Forbid();

        if (!TryParseMediaType(type, out var mediaType))
            mediaType = MediaType.Photo; // Par défaut: photo

        var uploadedMedias = new List<MediaDto>();
        var errors = new List<string>();

        for (int i = 0; i < files.Count; i++)
        {
            var file = files[i];
            var description = descriptions != null && i < descriptions.Count ? descriptions[i] : null;
            Stream? optimizedStreamToDispose = null;
            try
            {
                // Validation du fichier
                if (file.Length > 10 * 1024 * 1024)
                {
                    errors.Add($"Fichier trop volumineux: {file.FileName} (max 10MB)");
                    continue;
                }

                // Optimiser les images
                IFormFile fileToUpload = file;
                if (mediaType == MediaType.Photo && file.ContentType.StartsWith("image/"))
                {
                    var optimizedStream = await _imageOptimizationService.OptimizeImageAsync(
                        file.OpenReadStream(),
                        maxWidth: 2000,
                        maxHeight: 2000,
                        quality: 85,
                        cancellationToken);
                    if (optimizedStream != null)
                    {
                        optimizedStreamToDispose = optimizedStream;
                        fileToUpload = new FormFile(
                            optimizedStream,
                            0,
                            optimizedStream.Length,
                            file.Name,
                            System.IO.Path.ChangeExtension(file.FileName, ".jpg"))
                        {
                            Headers = file.Headers,
                            ContentType = "image/jpeg"
                        };
                    }
                    else
                    {
                        errors.Add($"Format non supporté: {file.FileName}");
                        continue;
                    }
                }

                var media = await _mediaService.AddAsync(propertyId, fileToUpload, mediaType, description, cancellationToken);

                uploadedMedias.Add(new MediaDto
                {
                    Id = media.Id,
                    Url = media.Url,
                    Type = media.Type.ToString(),
                    Description = media.Description,
                    Order = uploadedMedias.Count
                });
            }
            catch (Exception ex)
            {
                errors.Add($"Erreur lors du traitement de {file.FileName}: {ex.Message}");
            }
            finally
            {
                if (optimizedStreamToDispose != null)
                {
                    await optimizedStreamToDispose.DisposeAsync();
                }
            }
        }

        if (uploadedMedias.Count == 0 && errors.Count > 0)
        {
            return BadRequest(new { message = "Aucun fichier n'a pu être uploadé", errors });
        }

        return Ok(new
        {
            medias = uploadedMedias,
            errors = errors.Count > 0 ? errors : null
        });
    }

    /// <summary>
    /// Supprime un media d'un bien.
    /// </summary>
    /// <param name="propertyId">Identifiant du bien (depuis l'URL).</param>
    /// <param name="mediaId">Identifiant du media.</param>
    /// <param name="cancellationToken">Token d'annulation.</param>
    /// <response code="204">Supprime avec succès.</response>
    /// <response code="400">Parametres invalides.</response>
    /// <response code="401">Non authentifie.</response>
    /// <response code="403">Acces interdit.</response>
    /// <response code="404">Media ou bien introuvable.</response>
    [HttpDelete("{mediaId}")]
    public async Task<ActionResult> Delete(
        string propertyId,
        string mediaId,
        CancellationToken cancellationToken)
    {
        if (string.IsNullOrWhiteSpace(propertyId)) return BadRequest("propertyId requis");
        if (string.IsNullOrWhiteSpace(mediaId)) return BadRequest("mediaId requis");

        var userId = GetUserId();
        if (userId == null) return Unauthorized();

        var property = await _propertyService.GetByIdAsync(propertyId);
        if (property == null) return NotFound();
        if (!await CanAccessPropertyAsync(userId, property)) return Forbid();

        var removed = await _mediaService.DeleteAsync(propertyId, mediaId, cancellationToken);
        if (!removed) return NotFound();

        return NoContent();
    }

    /// <summary>
    /// Met à jour la description d'un média.
    /// </summary>
    /// <param name="propertyId">Identifiant du bien (depuis l'URL).</param>
    /// <param name="mediaId">Identifiant du media.</param>
    /// <param name="request">Nouvelle description.</param>
    /// <param name="cancellationToken">Token d'annulation.</param>
    /// <response code="200">Description mise à jour.</response>
    /// <response code="400">Parametres invalides.</response>
    /// <response code="401">Non authentifie.</response>
    /// <response code="403">Acces interdit.</response>
    /// <response code="404">Media ou bien introuvable.</response>
    [HttpPut("{mediaId}/description")]
    public async Task<ActionResult> UpdateDescription(
        string propertyId,
        string mediaId,
        [FromBody] UpdateMediaDescriptionRequest request,
        CancellationToken cancellationToken)
    {
        if (string.IsNullOrWhiteSpace(propertyId)) return BadRequest("propertyId requis");
        if (string.IsNullOrWhiteSpace(mediaId)) return BadRequest("mediaId requis");

        var userId = GetUserId();
        if (userId == null) return Unauthorized();

        var property = await _propertyService.GetByIdAsync(propertyId);
        if (property == null) return NotFound();
        if (!await CanAccessPropertyAsync(userId, property)) return Forbid();

        var updated = await _mediaService.UpdateDescriptionAsync(propertyId, mediaId, request.Description, cancellationToken);
        if (!updated) return NotFound();

        return Ok(new { message = "Description mise à jour avec succès" });
    }

    /// <summary>
    /// Reordonne les medias d'un bien.
    /// </summary>
    /// <param name="propertyId">Identifiant du bien (depuis l'URL).</param>
    /// <param name="mediaIds">Liste ordonnee des identifiants media.</param>
    /// <param name="cancellationToken">Token d'annulation.</param>
    /// <response code="200">Reordonne avec succès.</response>
    /// <response code="400">Parametres invalides.</response>
    /// <response code="401">Non authentifie.</response>
    /// <response code="403">Acces interdit.</response>
    /// <response code="404">Bien introuvable.</response>
    [HttpPut("reorder")]
    public async Task<ActionResult> Reorder(
        string propertyId,
        [FromBody] List<string> mediaIds,
        CancellationToken cancellationToken)
    {
        if (string.IsNullOrWhiteSpace(propertyId)) return BadRequest("propertyId requis");
        if (mediaIds == null || mediaIds.Count == 0) return BadRequest("mediaIds requis");

        var userId = GetUserId();
        if (userId == null) return Unauthorized();

        var property = await _propertyService.GetByIdAsync(propertyId);
        if (property == null) return NotFound();
        if (!await CanAccessPropertyAsync(userId, property)) return Forbid();

        await _mediaService.ReorderAsync(propertyId, mediaIds, cancellationToken);
        
        return Ok(new { message = "Medias réorganisés avec succès" });
    }

    private string? GetUserId()
    {
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (string.IsNullOrWhiteSpace(userId)) return null;
        if (!ObjectId.TryParse(userId, out _)) return null;
        return userId;
    }

    private async Task<bool> CanAccessPropertyAsync(string userId, Property property)
    {
        if (string.IsNullOrWhiteSpace(property.NegotiatorUserId)) return false;
        if (property.NegotiatorUserId == userId) return true;

        var userAgencies = await _userAgencyService.GetUserAgenciesAsync(userId);
        var agentAgencies = await _userAgencyService.GetUserAgenciesAsync(property.NegotiatorUserId);

        var userAgencyIds = userAgencies.Select(a => a.AgencyId).ToHashSet();
        return agentAgencies.Any(a => userAgencyIds.Contains(a.AgencyId));
    }

    private static bool TryParseMediaType(string? value, out MediaType type)
    {
        type = MediaType.Photo;
        if (string.IsNullOrWhiteSpace(value)) return true;

        if (!Enum.TryParse<MediaType>(value, true, out var result)) return false;
        if (result != MediaType.Photo && result != MediaType.Video) return false;

        type = result;
        return true;
    }
}
