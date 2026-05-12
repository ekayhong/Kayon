using Kayon.Api.Localization;

namespace Kayon.Api.Middleware;

/// <summary>
/// Middleware de détection automatique de la langue depuis les headers HTTP
/// Lit Accept-Language ou X-User-Language et configure LocalizationService
/// </summary>
public class LocalizationMiddleware
{
    private readonly RequestDelegate _next;
    private readonly ILogger<LocalizationMiddleware> _logger;

    public LocalizationMiddleware(RequestDelegate next, ILogger<LocalizationMiddleware> logger)
    {
        _next = next;
        _logger = logger;
    }

    public async Task InvokeAsync(HttpContext context)
    {
        // Obtenir l'instance Scoped de LocalizationService pour cette requête
        var localizationService = context.RequestServices.GetService<ILocalizationService>();

        if (localizationService != null)
        {
            // Priorité 1 : Header custom X-User-Language (plus simple pour Flutter)
            var customLanguage = context.Request.Headers["X-User-Language"].FirstOrDefault();
            
            // Priorité 2 : Header standard Accept-Language
            var acceptLanguage = context.Request.Headers["Accept-Language"].FirstOrDefault();

            // Déterminer la langue à utiliser
            var detectedLanguage = customLanguage ?? ParseAcceptLanguage(acceptLanguage);

            if (!string.IsNullOrEmpty(detectedLanguage))
            {
                localizationService.SetCulture(detectedLanguage);
                _logger.LogDebug("Culture détectée et définie : {Culture} (header: {Header})", 
                    localizationService.GetCulture(), 
                    customLanguage != null ? "X-User-Language" : "Accept-Language");
            }
            else
            {
                _logger.LogDebug("Aucune culture détectée, utilisation de la culture par défaut : {Culture}", 
                    localizationService.GetCulture());
            }
        }

        await _next(context);
    }

    /// <summary>
    /// Parse le header Accept-Language et retourne la langue principale
    /// Format : "fr-FR, fr;q=0.9, en;q=0.8" → retourne "fr-FR"
    /// </summary>
    private static string? ParseAcceptLanguage(string? acceptLanguage)
    {
        if (string.IsNullOrWhiteSpace(acceptLanguage))
            return null;

        // Le format est : "fr-FR,fr;q=0.9,en;q=0.8"
        // On prend la première langue (priorité la plus haute)
        var languages = acceptLanguage.Split(',');
        if (languages.Length == 0)
            return null;

        // Extraire la première langue sans le q-factor
        var primaryLanguage = languages[0].Trim();
        var semicolonIndex = primaryLanguage.IndexOf(';');
        
        return semicolonIndex > 0 
            ? primaryLanguage.Substring(0, semicolonIndex).Trim() 
            : primaryLanguage;
    }
}
