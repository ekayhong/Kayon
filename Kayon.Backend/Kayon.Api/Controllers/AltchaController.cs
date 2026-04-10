using Microsoft.AspNetCore.Mvc;
using Kayon.Api.Services;

namespace Kayon.Api.Controllers;

/// <summary>
/// Contrôleur ALTCHA pour la génération de challenges
/// Route de base: /api/altcha
/// </summary>
[ApiController]
[Route("api/[controller]")]
public class AltchaController : ControllerBase
{
    private readonly IAltchaService _altchaService;
    private readonly ILogger<AltchaController> _logger;

    public AltchaController(IAltchaService altchaService, ILogger<AltchaController> logger)
    {
        _altchaService = altchaService;
        _logger = logger;
    }

    /// <summary>
    /// Génère un nouveau challenge ALTCHA
    /// GET /api/altcha/challenge
    /// </summary>
    /// <returns>Challenge ALTCHA</returns>
    [HttpGet("challenge")]
    public ActionResult<AltchaChallenge> GetChallenge()
    {
        try
        {
            var challenge = _altchaService.GenerateChallenge();
            return Ok(challenge);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Erreur lors de la génération du challenge ALTCHA");
            return StatusCode(500, new { message = "Erreur interne du serveur" });
        }
    }
}
