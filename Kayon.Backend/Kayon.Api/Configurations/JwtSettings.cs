// Configuration JWT pour l'authentification
// Paramètres pour la génération et validation des tokens JWT

namespace Kayon.Api.Configurations;

/// <summary>
/// Configuration JWT (JSON Web Token)
/// JWT = système d'authentification sécurisé pour les API
/// Le token contient les informations utilisateur cryptées
/// </summary>
public class JwtSettings
{
    /// <summary>
    /// Clé secrète pour signer les tokens JWT
    /// IMPORTANT: Doit être complexe et gardée secrète en production
    /// Utilisée pour vérifier l'authenticité du token
    /// </summary>
    public string SecretKey { get; set; } = string.Empty;

    /// <summary>
    /// Émetteur du token (qui a créé le token)
    /// Généralement le nom de votre API/application
    /// </summary>
    public string Issuer { get; set; } = string.Empty;

    /// <summary>
    /// Audience du token (pour qui le token est destiné)
    /// Généralement le nom de votre application cliente
    /// </summary>
    public string Audience { get; set; } = string.Empty;

    /// <summary>
    /// Durée de vie du token en minutes
    /// Après ce délai, le token expire et l'utilisateur doit se reconnecter
    /// Recommandé: 60-120 minutes pour une app mobile
    /// </summary>
    public int ExpirationInMinutes { get; set; } = 60;

    /// <summary>
    /// Durée de vie du refresh token en jours
    /// Le refresh token permet de renouveler le token principal
    /// Recommandé: 7-30 jours
    /// </summary>
    public int RefreshTokenExpirationInDays { get; set; } = 7;

    /// <summary>
    /// Tolérance d'horloge (en secondes) lors de la validation du JWT.
    /// Permet d'absorber de légers décalages de temps client/serveur.
    /// </summary>
    public int ClockSkewSeconds { get; set; } = 120;
}