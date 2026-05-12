// Contrôleur d'authentification
// Gère la connexion, déconnexion et rafraîchissement des tokens JWT

using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Authorization;
using Microsoft.Extensions.Caching.Memory;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.Tokens;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Cryptography;
using System.Security.Claims;
using System.Text;
using Kayon.Api.Services;
using Kayon.Api.DTOs;
using Kayon.Api.Configurations;
using Kayon.Api.Models;

namespace Kayon.Api.Controllers;

/// <summary>
/// Contrôleur d'authentification
/// Route de base: /api/auth
/// </summary>
[ApiController]
[Route("api/[controller]")]
public class AuthController : ControllerBase
{
    private readonly IUserService _userService;
    private readonly IUserAgencyService _userAgencyService;
    private readonly JwtSettings _jwtSettings;
    private readonly ILogger<AuthController> _logger;
    private readonly IAltchaService _altchaService;
    private readonly IMemoryCache _cache;
    private readonly IConfiguration _configuration;

    private const int ResetTokenTtlMinutes = 10;
    private const int ForgotAttemptsWindowMinutes = 10;
    private const int MaxForgotAttemptsPerWindow = 5;

    public AuthController(
        IUserService userService,
        IUserAgencyService userAgencyService,
        IOptions<JwtSettings> jwtSettings,
        ILogger<AuthController> logger,
        IAltchaService altchaService,
        IMemoryCache cache,
        IConfiguration configuration)
    {
        _userService = userService;
        _userAgencyService = userAgencyService;
        _jwtSettings = jwtSettings.Value;
        _logger = logger;
        _altchaService = altchaService;
        _cache = cache;
        _configuration = configuration;
    }

    /// <summary>
    /// Connexion BackOffice (SuperAdmin uniquement, sans ALTCHA, protégé par X-BackOffice-Key)
    /// POST /api/auth/backoffice-login
    /// </summary>
    [HttpPost("backoffice-login")]
    [AllowAnonymous]
    public async Task<ActionResult<ApiResponseDto<LoginResponseDto>>> BackOfficeLogin([FromBody] BackOfficeLoginRequestDto request)
    {
        // Vérifier la clé BackOffice
        var expectedKey = _configuration["BackOfficeApiKey"];
        var providedKey = Request.Headers["X-BackOffice-Key"].FirstOrDefault();

        if (string.IsNullOrEmpty(expectedKey) || providedKey != expectedKey)
        {
            _logger.LogWarning("Tentative de connexion BackOffice avec clé invalide");
            return Unauthorized(new ApiResponseDto<LoginResponseDto>
            {
                Success = false,
                Message = "Accès non autorisé"
            });
        }

        if (string.IsNullOrWhiteSpace(request.Email) || string.IsNullOrWhiteSpace(request.Password))
        {
            return BadRequest(new ApiResponseDto<LoginResponseDto>
            {
                Success = false,
                Message = "Email et mot de passe requis"
            });
        }

        var user = await _userService.ValidateCredentialsAsync(request.Email, request.Password);

        if (user == null || user.Role != UserRole.SuperAdmin)
        {
            _logger.LogWarning("Connexion BackOffice refusée pour {Email}", request.Email);
            return BadRequest(new ApiResponseDto<LoginResponseDto>
            {
                Success = false,
                Message = "Identifiants invalides ou accès non autorisé"
            });
        }

        var accessToken = await GenerateAccessToken(user);
        var refreshToken = GenerateRefreshToken();

        await _userService.SetRefreshTokenAsync(
            user.Id,
            refreshToken,
            DateTime.UtcNow.AddDays(_jwtSettings.RefreshTokenExpirationInDays)
        );

        _logger.LogInformation("Connexion BackOffice réussie pour {Email}", request.Email);

        return Ok(new ApiResponseDto<LoginResponseDto>
        {
            Success = true,
            Message = "Connexion réussie",
            Data = new LoginResponseDto
            {
                AccessToken = accessToken,
                RefreshToken = refreshToken,
                ExpiresAt = DateTime.UtcNow.AddMinutes(_jwtSettings.ExpirationInMinutes),
                User = MapUserToDto(user)
            }
        });
    }

    /// <summary>
    /// Connexion utilisateur
    /// POST /api/auth/login
    /// </summary>
    /// <param name="request">Email et mot de passe</param>
    /// <returns>Token JWT et informations utilisateur</returns>
    [HttpPost("login")]
    public async Task<ActionResult<ApiResponseDto<LoginResponseDto>>> Login([FromBody] LoginRequestDto request)    {
        try
        {
            // Validation des paramètres d'entrée
            if (request == null)
            {
                return BadRequest(new ApiResponseDto<LoginResponseDto>
                {
                    Success = false,
                    Message = "Requête invalide",
                    Errors = new List<string> { "Les données de connexion sont requises" }
                });
            }
            
            if (string.IsNullOrWhiteSpace(request.Email) || string.IsNullOrWhiteSpace(request.Password))
            {
                return BadRequest(new ApiResponseDto<LoginResponseDto>
                {
                    Success = false,
                    Message = "Email et mot de passe requis",
                    Errors = new List<string> { "Tous les champs sont obligatoires" }
                });
            }

            // Valider le challenge ALTCHA
            if (string.IsNullOrWhiteSpace(request.AltchaPayload))
            {
                return BadRequest(new ApiResponseDto<LoginResponseDto>
                {
                    Success = false,
                    Message = "Validation ALTCHA requise",
                    Errors = new List<string> { "Le challenge de sécurité n'est pas résolu" }
                });
            }

            var isAltchaValid = await _altchaService.ValidatePayloadAsync(request.AltchaPayload);
            if (!isAltchaValid)
            {
                _logger.LogWarning("Challenge ALTCHA invalide pour {Email}", request.Email);
                return BadRequest(new ApiResponseDto<LoginResponseDto>
                {
                    Success = false,
                    Message = "Validation ALTCHA échouée",
                    Errors = new List<string> { "Le challenge de sécurité n'est pas valide" }
                });
            }

            // Validation des identifiants
            var user = await _userService.ValidateCredentialsAsync(request.Email, request.Password);
            
            if (user == null)
            {
                _logger.LogWarning("Tentative de connexion échouée pour {Email}", request.Email);
                return BadRequest(new ApiResponseDto<LoginResponseDto>
                {
                    Success = false,
                    Message = "Email ou mot de passe incorrect",
                    Errors = new List<string> { "Identifiants invalides" }
                });
            }

            // Générer les tokens JWT
            var accessToken = await GenerateAccessToken(user);
            var refreshToken = GenerateRefreshToken();
            var expiresAt = DateTime.UtcNow.AddMinutes(_jwtSettings.ExpirationInMinutes);

            // Stocker le refresh token en base
            await _userService.SetRefreshTokenAsync(
                user.Id, 
                refreshToken, 
                DateTime.UtcNow.AddDays(_jwtSettings.RefreshTokenExpirationInDays)
            );

            var response = new LoginResponseDto
            {
                AccessToken = accessToken,
                RefreshToken = refreshToken,
                ExpiresAt = expiresAt,
                User = MapUserToDto(user)
            };

            _logger.LogInformation("Connexion réussie pour {Email}", request.Email);

            return Ok(new ApiResponseDto<LoginResponseDto>
            {
                Success = true,
                Message = "Connexion réussie",
                Data = response
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Erreur lors de la connexion pour {Email}", request.Email);
            return StatusCode(500, new ApiResponseDto<LoginResponseDto>
            {
                Success = false,
                Message = "Erreur interne du serveur",
                Errors = new List<string> { "Une erreur inattendue s'est produite" }
            });
        }
    }

    /// <summary>
    /// Configure récupération sécurisée sans email (TOTP + recovery codes)
    /// POST /api/auth/recovery/setup
    /// </summary>
    [HttpPost("recovery/setup")]
    [Authorize]
    public async Task<ActionResult<ApiResponseDto<PasswordRecoverySetupResponseDto>>> SetupPasswordRecovery()
    {
        try
        {
            var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
            if (string.IsNullOrWhiteSpace(userId))
            {
                return Unauthorized(new ApiResponseDto<PasswordRecoverySetupResponseDto>
                {
                    Success = false,
                    Message = "Utilisateur non authentifié"
                });
            }

            var user = await _userService.GetByIdAsync(userId);
            if (user == null)
            {
                return NotFound(new ApiResponseDto<PasswordRecoverySetupResponseDto>
                {
                    Success = false,
                    Message = "Utilisateur non trouvé"
                });
            }

            var secret = GenerateBase32Secret();
            var recoveryCodes = GenerateRecoveryCodes(8);
            var recoveryCodeHashes = recoveryCodes
                .Select(code => BCrypt.Net.BCrypt.HashPassword(code, workFactor: 12))
                .ToList();

            var configured = await _userService.ConfigureRecoveryAsync(userId, secret, recoveryCodeHashes);
            if (!configured)
            {
                return StatusCode(500, new ApiResponseDto<PasswordRecoverySetupResponseDto>
                {
                    Success = false,
                    Message = "Impossible de configurer la récupération"
                });
            }

            var issuer = "Kayon";
            var account = user.Email;
            var otpauthUri = $"otpauth://totp/{Uri.EscapeDataString(issuer)}:{Uri.EscapeDataString(account)}?secret={secret}&issuer={Uri.EscapeDataString(issuer)}&digits=6&period=30&algorithm=SHA1";

            return Ok(new ApiResponseDto<PasswordRecoverySetupResponseDto>
            {
                Success = true,
                Message = "Récupération sécurisée configurée",
                Data = new PasswordRecoverySetupResponseDto
                {
                    Secret = secret,
                    OtpauthUri = otpauthUri,
                    RecoveryCodes = recoveryCodes
                }
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Erreur SetupPasswordRecovery");
            return StatusCode(500, new ApiResponseDto<PasswordRecoverySetupResponseDto>
            {
                Success = false,
                Message = "Erreur interne du serveur"
            });
        }
    }

    /// <summary>
    /// Démarre un reset de mot de passe sans email via TOTP ou recovery code
    /// POST /api/auth/forgot-password/start
    /// </summary>
    [HttpPost("forgot-password/start")]
    [AllowAnonymous]
    public async Task<ActionResult<ApiResponseDto<ForgotPasswordStartResponseDto>>> StartForgotPassword([FromBody] ForgotPasswordStartRequestDto request)
    {
        try
        {
            if (request == null || string.IsNullOrWhiteSpace(request.Email) || string.IsNullOrWhiteSpace(request.RecoveryCode))
            {
                return BadRequest(new ApiResponseDto<ForgotPasswordStartResponseDto>
                {
                    Success = false,
                    Message = "Email et code de récupération requis"
                });
            }

            if (string.IsNullOrWhiteSpace(request.AltchaPayload))
            {
                return BadRequest(new ApiResponseDto<ForgotPasswordStartResponseDto>
                {
                    Success = false,
                    Message = "Validation ALTCHA requise"
                });
            }

            var isAltchaValid = await _altchaService.ValidatePayloadAsync(request.AltchaPayload);
            if (!isAltchaValid)
            {
                return BadRequest(new ApiResponseDto<ForgotPasswordStartResponseDto>
                {
                    Success = false,
                    Message = "Validation ALTCHA échouée"
                });
            }

            var clientIp = HttpContext.Connection.RemoteIpAddress?.ToString() ?? "unknown";
            var attemptKey = $"forgot:attempts:{clientIp}:{request.Email.Trim().ToLowerInvariant()}";
            var attempts = _cache.GetOrCreate(attemptKey, entry =>
            {
                entry.AbsoluteExpirationRelativeToNow = TimeSpan.FromMinutes(ForgotAttemptsWindowMinutes);
                return 0;
            });

            if (attempts >= MaxForgotAttemptsPerWindow)
            {
                return StatusCode(429, new ApiResponseDto<ForgotPasswordStartResponseDto>
                {
                    Success = false,
                    Message = "Trop de tentatives, réessayez plus tard"
                });
            }

            var user = await _userService.GetByEmailAsync(request.Email);
            if (user == null || !user.IsRecoveryEnabled)
            {
                _cache.Set(attemptKey, attempts + 1, TimeSpan.FromMinutes(ForgotAttemptsWindowMinutes));
                return BadRequest(new ApiResponseDto<ForgotPasswordStartResponseDto>
                {
                    Success = false,
                    Message = "Code de récupération invalide"
                });
            }

            var recoveryFactor = request.RecoveryCode.Trim().Replace(" ", string.Empty);
            var isTotp = recoveryFactor.Length == 6 && recoveryFactor.All(char.IsDigit);
            var factorValid = false;

            if (isTotp && !string.IsNullOrWhiteSpace(user.TotpRecoverySecret))
            {
                factorValid = ValidateTotpCode(user.TotpRecoverySecret, recoveryFactor);
            }
            else
            {
                factorValid = await _userService.TryConsumeRecoveryCodeAsync(user.Id, request.RecoveryCode.Trim());
            }

            if (!factorValid)
            {
                _cache.Set(attemptKey, attempts + 1, TimeSpan.FromMinutes(ForgotAttemptsWindowMinutes));
                return BadRequest(new ApiResponseDto<ForgotPasswordStartResponseDto>
                {
                    Success = false,
                    Message = "Code de récupération invalide"
                });
            }

            _cache.Remove(attemptKey);

            var resetToken = GenerateSecureToken();
            var resetKey = $"forgot:reset:{resetToken}";
            var expiresAt = DateTime.UtcNow.AddMinutes(ResetTokenTtlMinutes);

            _cache.Set(resetKey, user.Id, TimeSpan.FromMinutes(ResetTokenTtlMinutes));

            return Ok(new ApiResponseDto<ForgotPasswordStartResponseDto>
            {
                Success = true,
                Message = "Vérification réussie",
                Data = new ForgotPasswordStartResponseDto
                {
                    ResetToken = resetToken,
                    ExpiresAt = expiresAt
                }
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Erreur StartForgotPassword");
            return StatusCode(500, new ApiResponseDto<ForgotPasswordStartResponseDto>
            {
                Success = false,
                Message = "Erreur interne du serveur"
            });
        }
    }

    /// <summary>
    /// Finalise la réinitialisation du mot de passe
    /// POST /api/auth/forgot-password/reset
    /// </summary>
    [HttpPost("forgot-password/reset")]
    [AllowAnonymous]
    public async Task<ActionResult<ApiResponseDto<object>>> ResetForgotPassword([FromBody] ForgotPasswordResetRequestDto request)
    {
        try
        {
            if (request == null || string.IsNullOrWhiteSpace(request.ResetToken) || string.IsNullOrWhiteSpace(request.NewPassword))
            {
                return BadRequest(new ApiResponseDto<object>
                {
                    Success = false,
                    Message = "Token et nouveau mot de passe requis"
                });
            }

            if (!IsStrongPassword(request.NewPassword))
            {
                return BadRequest(new ApiResponseDto<object>
                {
                    Success = false,
                    Message = "Mot de passe insuffisamment robuste",
                    Errors = new List<string>
                    {
                        "Minimum 12 caractères, 1 majuscule, 1 minuscule, 1 chiffre et 1 caractère spécial"
                    }
                });
            }

            var resetKey = $"forgot:reset:{request.ResetToken}";
            if (!_cache.TryGetValue<string>(resetKey, out var userId) || string.IsNullOrWhiteSpace(userId))
            {
                return BadRequest(new ApiResponseDto<object>
                {
                    Success = false,
                    Message = "Token de reset invalide ou expiré"
                });
            }

            var resetOk = await _userService.ResetPasswordAsync(userId, request.NewPassword);
            if (!resetOk)
            {
                return StatusCode(500, new ApiResponseDto<object>
                {
                    Success = false,
                    Message = "Impossible de réinitialiser le mot de passe"
                });
            }

            _cache.Remove(resetKey);

            return Ok(new ApiResponseDto<object>
            {
                Success = true,
                Message = "Mot de passe réinitialisé avec succès"
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Erreur ResetForgotPassword");
            return StatusCode(500, new ApiResponseDto<object>
            {
                Success = false,
                Message = "Erreur interne du serveur"
            });
        }
    }

    /// <summary>
    /// Rafraîchissement du token d'accès
    /// POST /api/auth/refresh
    /// </summary>
    /// <param name="request">Refresh token</param>
    /// <returns>Nouveau token d'accès</returns>
    [HttpPost("refresh")]
    public async Task<ActionResult<ApiResponseDto<LoginResponseDto>>> RefreshToken([FromBody] RefreshTokenRequestDto request)
    {
        try
        {
            // Valider le refresh token
            var user = await _userService.GetByRefreshTokenAsync(request.RefreshToken);
            
            if (user == null)
            {
                return BadRequest(new ApiResponseDto<LoginResponseDto>
                {
                    Success = false,
                    Message = "Refresh token invalide ou expiré",
                    Errors = new List<string> { "Token invalide" }
                });
            }

            // Générer de nouveaux tokens
            var accessToken = await GenerateAccessToken(user);
            var newRefreshToken = GenerateRefreshToken();
            var expiresAt = DateTime.UtcNow.AddMinutes(_jwtSettings.ExpirationInMinutes);

            // Mettre à jour le refresh token en base
            await _userService.SetRefreshTokenAsync(
                user.Id, 
                newRefreshToken, 
                DateTime.UtcNow.AddDays(_jwtSettings.RefreshTokenExpirationInDays)
            );

            var response = new LoginResponseDto
            {
                AccessToken = accessToken,
                RefreshToken = newRefreshToken,
                ExpiresAt = expiresAt,
                User = MapUserToDto(user)
            };

            return Ok(new ApiResponseDto<LoginResponseDto>
            {
                Success = true,
                Message = "Token rafraîchi avec succès",
                Data = response
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Erreur lors du rafraîchissement du token");
            return StatusCode(500, new ApiResponseDto<LoginResponseDto>
            {
                Success = false,
                Message = "Erreur interne du serveur"
            });
        }
    }

    /// <summary>
    /// Déconnexion utilisateur
    /// POST /api/auth/logout
    /// Révoque le refresh token
    /// </summary>
    /// <returns>Confirmation de déconnexion</returns>
    [HttpPost("logout")]
    [Authorize] // Nécessite d'être connecté
    public async Task<ActionResult<ApiResponseDto<object>>> Logout()
    {
        try
        {
            // Récupérer l'ID utilisateur depuis le token JWT
            var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
            
            if (!string.IsNullOrEmpty(userId))
            {
                // Révoquer le refresh token
                await _userService.RevokeRefreshTokenAsync(userId);
            }

            return Ok(new ApiResponseDto<object>
            {
                Success = true,
                Message = "Déconnexion réussie"
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Erreur lors de la déconnexion");
            return StatusCode(500, new ApiResponseDto<object>
            {
                Success = false,
                Message = "Erreur interne du serveur"
            });
        }
    }

    /// <summary>
    /// Récupère les informations de l'utilisateur connecté
    /// GET /api/auth/me
    /// </summary>
    /// <returns>Informations utilisateur</returns>
    [HttpGet("me")]
    [Authorize]
    public async Task<ActionResult<ApiResponseDto<UserDto>>> GetCurrentUser()
    {
        try
        {
            var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
            
            if (string.IsNullOrEmpty(userId))
            {
                return BadRequest(new ApiResponseDto<UserDto>
                {
                    Success = false,
                    Message = "Utilisateur non trouvé"
                });
            }

            var user = await _userService.GetByIdAsync(userId);
            
            if (user == null)
            {
                return NotFound(new ApiResponseDto<UserDto>
                {
                    Success = false,
                    Message = "Utilisateur non trouvé"
                });
            }

            return Ok(new ApiResponseDto<UserDto>
            {
                Success = true,
                Message = "Utilisateur récupéré avec succès",
                Data = MapUserToDto(user)
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Erreur lors de la récupération de l'utilisateur");
            return StatusCode(500, new ApiResponseDto<UserDto>
            {
                Success = false,
                Message = "Erreur interne du serveur"
            });
        }
    }

    #region Méthodes privées

    /// <summary>
    /// Génère un token d'accès JWT
    /// </summary>
    /// <param name="user">Utilisateur</param>
    /// <returns>Token JWT</returns>
    private async Task<string> GenerateAccessToken(User user)
    {
        var tokenHandler = new JwtSecurityTokenHandler();
        var key = Encoding.UTF8.GetBytes(_jwtSettings.SecretKey);

        // Claims = informations stockées dans le token
        var claims = new List<Claim>
        {
            new(ClaimTypes.NameIdentifier, user.Id),
            new(ClaimTypes.Email, user.Email),
            new(ClaimTypes.Name, user.FullName),
            // Claim role standard pour [Authorize(Roles = ...)]
            new(ClaimTypes.Role, user.Role.ToString()),
            // "role" en minuscules pour le BackOffice (SuperAdmin → "superadmin")
            new("role", user.Role == UserRole.SuperAdmin ? "superadmin" : user.Role.ToString()),
            new("FirstName", user.FirstName),
            new("LastName", user.LastName)
        };

        // Récupérer l'agencyId de l'utilisateur
        var agencyId = await _userService.GetUserPrimaryAgencyIdAsync(user.Id);
        if (!string.IsNullOrEmpty(agencyId))
        {
            claims.Add(new Claim("agencyId", agencyId));
        }

        var userAgencyIds = (await _userAgencyService.GetUserAgenciesAsync(user.Id))
            .Select(ua => ua.AgencyId)
            .Where(id => !string.IsNullOrWhiteSpace(id))
            .Distinct(StringComparer.Ordinal)
            .ToList();

        if (userAgencyIds.Count > 0)
        {
            claims.Add(new Claim("agencyIds", string.Join(',', userAgencyIds)));
        }


        var tokenDescriptor = new SecurityTokenDescriptor
        {
            Subject = new ClaimsIdentity(claims),
            Expires = DateTime.UtcNow.AddMinutes(_jwtSettings.ExpirationInMinutes),
            Issuer = _jwtSettings.Issuer,
            Audience = _jwtSettings.Audience,
            SigningCredentials = new SigningCredentials(
                new SymmetricSecurityKey(key), 
                SecurityAlgorithms.HmacSha256Signature)
        };

        var token = tokenHandler.CreateToken(tokenDescriptor);
        return tokenHandler.WriteToken(token);
    }

    /// <summary>
    /// Génère un refresh token aléatoire
    /// </summary>
    /// <returns>Refresh token</returns>
    private string GenerateRefreshToken()
    {
        var randomBytes = new byte[32];
        using var rng = System.Security.Cryptography.RandomNumberGenerator.Create();
        rng.GetBytes(randomBytes);
        return Convert.ToBase64String(randomBytes);
    }

    private static string GenerateSecureToken()
    {
        var randomBytes = new byte[32];
        using var rng = RandomNumberGenerator.Create();
        rng.GetBytes(randomBytes);
        return Convert.ToHexString(randomBytes).ToLowerInvariant();
    }

    private static string GenerateBase32Secret()
    {
        var randomBytes = new byte[20];
        using var rng = RandomNumberGenerator.Create();
        rng.GetBytes(randomBytes);
        return Base32Encode(randomBytes);
    }

    private static List<string> GenerateRecoveryCodes(int count)
    {
        var codes = new List<string>(count);
        const string alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";

        for (var i = 0; i < count; i++)
        {
            var bytes = new byte[8];
            using var rng = RandomNumberGenerator.Create();
            rng.GetBytes(bytes);
            var chars = bytes.Select(b => alphabet[b % alphabet.Length]).ToArray();
            codes.Add(new string(chars, 0, 4) + "-" + new string(chars, 4, 4));
        }

        return codes;
    }

    private static bool IsStrongPassword(string password)
    {
        if (password.Length < 12) return false;
        if (!password.Any(char.IsUpper)) return false;
        if (!password.Any(char.IsLower)) return false;
        if (!password.Any(char.IsDigit)) return false;
        return password.Any(ch => !char.IsLetterOrDigit(ch));
    }

    private static bool ValidateTotpCode(string base32Secret, string code)
    {
        if (string.IsNullOrWhiteSpace(base32Secret) || string.IsNullOrWhiteSpace(code) || code.Length != 6)
            return false;

        var secretBytes = Base32Decode(base32Secret);
        var currentStep = DateTimeOffset.UtcNow.ToUnixTimeSeconds() / 30;

        for (long offset = -1; offset <= 1; offset++)
        {
            var expected = ComputeTotp(secretBytes, currentStep + offset);
            if (expected == code)
                return true;
        }

        return false;
    }

    private static string ComputeTotp(byte[] secret, long timestep)
    {
        var counter = BitConverter.GetBytes(timestep);
        if (BitConverter.IsLittleEndian)
            Array.Reverse(counter);

        using var hmac = new HMACSHA1(secret);
        var hash = hmac.ComputeHash(counter);
        var offset = hash[^1] & 0x0F;

        var binaryCode = ((hash[offset] & 0x7F) << 24)
                         | (hash[offset + 1] << 16)
                         | (hash[offset + 2] << 8)
                         | hash[offset + 3];

        var otp = binaryCode % 1_000_000;
        return otp.ToString("D6");
    }

    private static string Base32Encode(byte[] data)
    {
        const string alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567";

        var output = new StringBuilder((data.Length + 7) * 8 / 5);
        int bitBuffer = data[0];
        int next = 1;
        int bitsLeft = 8;

        while (bitsLeft > 0 || next < data.Length)
        {
            if (bitsLeft < 5)
            {
                if (next < data.Length)
                {
                    bitBuffer <<= 8;
                    bitBuffer |= data[next++] & 0xFF;
                    bitsLeft += 8;
                }
                else
                {
                    var pad = 5 - bitsLeft;
                    bitBuffer <<= pad;
                    bitsLeft += pad;
                }
            }

            var index = 0x1F & (bitBuffer >> (bitsLeft - 5));
            bitsLeft -= 5;
            output.Append(alphabet[index]);
        }

        return output.ToString();
    }

    private static byte[] Base32Decode(string base32)
    {
        const string alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567";
        var cleaned = base32.Trim().Replace("=", string.Empty).Replace(" ", string.Empty).ToUpperInvariant();

        var output = new List<byte>();
        int bitBuffer = 0;
        int bitsLeft = 0;

        foreach (var c in cleaned)
        {
            var val = alphabet.IndexOf(c);
            if (val < 0)
                throw new FormatException("Secret TOTP invalide");

            bitBuffer = (bitBuffer << 5) | val;
            bitsLeft += 5;

            if (bitsLeft >= 8)
            {
                output.Add((byte)((bitBuffer >> (bitsLeft - 8)) & 0xFF));
                bitsLeft -= 8;
            }
        }

        return output.ToArray();
    }

    /// <summary>
    /// Convertit un User en UserDto
    /// </summary>
    /// <param name="user">Modèle utilisateur</param>
    /// <returns>DTO utilisateur</returns>
    private UserDto MapUserToDto(User user)
    {
        return new UserDto
        {
            Id = user.Id,
            Email = user.Email,
            FirstName = user.FirstName,
            LastName = user.LastName,
            Role = user.Role.ToString(),
            ProfileImageUrl = user.ProfileImageUrl,
            Phone = user.PhoneNumber,
            IsActive = user.IsActive,
            CreatedAt = user.CreatedAt,
            LastLogin = user.LastLoginAt,
            ThemeMode = user.ThemeMode.ToString(),
            FullName = user.FullName,
            RoleDisplayName = user.RoleDisplayName
        };
    }

    #endregion
}