namespace Kayon.SocialService.Api.Configurations;

/// <summary>
/// Configuration JWT pour authentification.
/// Doit rester alignee avec Kayon.Api.
/// </summary>
public class JwtSettings
{
    public string SecretKey { get; set; } = string.Empty;
    public string Issuer { get; set; } = "Kayon.Api";
    public string Audience { get; set; } = "Kayon.Mobile";
    public int ExpirationInMinutes { get; set; } = 60;
    public int RefreshTokenExpirationInDays { get; set; } = 7;
    public int ClockSkewSeconds { get; set; } = 120;
}
