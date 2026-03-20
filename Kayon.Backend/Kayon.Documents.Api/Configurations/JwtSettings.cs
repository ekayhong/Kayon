namespace Kayon.Documents.Api.Configurations;

/// <summary>
/// Configuration JWT pour authentification
/// Doit être identique à Kayon.Api pour cohérence
/// </summary>
public class JwtSettings
{
    /// <summary>
    /// Clé secrète pour signer les tokens
    /// ⚠️ PAS D'OBJET SENSIBLE: utiliser les variables d'environnement en production
    /// </summary>
    public string SecretKey { get; set; } = string.Empty;

    /// <summary>
    /// Émetteur du token
    /// </summary>
    public string Issuer { get; set; } = "Kayon.Api";

    /// <summary>
    /// Audience du token (client autorisé)
    /// </summary>
    public string Audience { get; set; } = "Kayon.Mobile";

    /// <summary>
    /// Durée de vie du token en minutes
    /// </summary>
    public int ExpirationInMinutes { get; set; } = 60;

    /// <summary>
    /// Durée de vie du refresh token en jours
    /// </summary>
    public int RefreshTokenExpirationInDays { get; set; } = 7;

    /// <summary>
    /// Tolérance d'horloge (en secondes) lors de la validation JWT.
    /// </summary>
    public int ClockSkewSeconds { get; set; } = 120;
}
