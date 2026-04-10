using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using System.Text.Json.Serialization;
using Microsoft.Extensions.Caching.Memory;

namespace Kayon.Api.Services;

public interface IAltchaService
{
    AltchaChallenge GenerateChallenge();
    Task<bool> ValidatePayloadAsync(string payload);
}

public class AltchaService : IAltchaService
{
    private readonly IConfiguration _configuration;
    private readonly ILogger<AltchaService> _logger;
    private readonly IMemoryCache _cache;
    private readonly string _hmacKey;
    private const string CACHE_PREFIX = "altcha:used:";
    private const int CHALLENGE_EXPIRATION_MINUTES = 5;

    public AltchaService(IConfiguration configuration, ILogger<AltchaService> logger, IMemoryCache cache)
    {
        _configuration = configuration;
        _logger = logger;
        _cache = cache;
        _hmacKey = _configuration["Altcha:HmacKey"] ?? GenerateRandomKey();
        
        if (_configuration["Altcha:HmacKey"] == null)
        {
            _logger.LogWarning("Altcha:HmacKey n'est pas configuré. Une clé aléatoire a été générée.");
        }
    }

    public AltchaChallenge GenerateChallenge()
    {
        // Générer un salt aléatoire
        var salt = GenerateRandomSalt();
        
        // Générer un nombre aléatoire (difficulté du challenge)
        var maxNumber = _configuration.GetValue<int>("Altcha:MaxNumber", 100000);
        var number = Random.Shared.Next(1, maxNumber);
        
        // Calculer le hash du challenge
        var challengeString = $"{salt}{number}";
        var challenge = ComputeSHA256(challengeString);
        
        // Timestamp d'expiration (5 minutes)
        var expiresAt = DateTimeOffset.UtcNow.AddMinutes(CHALLENGE_EXPIRATION_MINUTES).ToUnixTimeSeconds();
        
        // Créer la signature HMAC (incluant expiresAt pour éviter la modification)
        var dataToSign = $"{challenge}:{expiresAt}";
        var signature = ComputeHMAC(_hmacKey, dataToSign);
        
        return new AltchaChallenge
        {
            Algorithm = "SHA-256",
            Challenge = challenge,
            MaxNumber = maxNumber,
            Salt = salt,
            Signature = signature,
            ExpiresAt = expiresAt
        };
    }

    public Task<bool> ValidatePayloadAsync(string payload)
    {
        var isValid = false;
        try
        {
            _logger.LogDebug("🔍 Validation du payload ALTCHA: {PayloadRaw}", payload);
            
            // Décoder le payload JSON
            var payloadObj = JsonSerializer.Deserialize<AltchaPayload>(payload);
            
            if (payloadObj == null)
            {
                _logger.LogWarning("Payload ALTCHA invalide (null)");
                return Task.FromResult(false);
            }

            if (string.IsNullOrWhiteSpace(payloadObj.Challenge) || string.IsNullOrWhiteSpace(payloadObj.Signature))
            {
                _logger.LogWarning("Payload ALTCHA incomplet (challenge/signature manquant)");
                return Task.FromResult(false);
            }

            _logger.LogDebug("📦 Payload décodé - Algorithm: {Alg}, ExpiresAt: {Exp}, Challenge: {Ch}, Salt: {Sa}, Number: {Num}, Signature: {Sig}", 
                payloadObj.Algorithm, 
                payloadObj.ExpiresAt, 
                payloadObj.Challenge?.Length > 16 ? payloadObj.Challenge.Substring(0, 16) : payloadObj.Challenge ?? "null",
                payloadObj.Salt?.Length > 8 ? payloadObj.Salt.Substring(0, 8) : payloadObj.Salt ?? "null", 
                payloadObj.Number, 
                payloadObj.Signature?.Length > 16 ? payloadObj.Signature.Substring(0, 16) : payloadObj.Signature ?? "null");

            // Vérifier l'algorithme
            if (payloadObj.Algorithm != "SHA-256")
            {
                _logger.LogWarning("Algorithme ALTCHA non supporté: {Algorithm}", payloadObj.Algorithm);
                return Task.FromResult(false);
            }

            // Vérifier l'expiration du challenge
            if (payloadObj.ExpiresAt > 0)
            {
                var now = DateTimeOffset.UtcNow.ToUnixTimeSeconds();
                if (now > payloadObj.ExpiresAt)
                {
                    _logger.LogWarning("Challenge ALTCHA expiré (expiresAt: {ExpiresAt}, now: {Now})", payloadObj.ExpiresAt, now);
                    return Task.FromResult(false);
                }
            }

            // Vérifier la signature
            // Format nouveau : {challenge}:{expiresAt}
            // Format ancien (rétrocompatibilité) : {challenge}
            var dataToSign = $"{payloadObj.Challenge}:{payloadObj.ExpiresAt}"; 
            var expectedSignature = ComputeHMAC(_hmacKey, dataToSign);
            
            // Si la signature nouvelle ne correspond pas, essayer l'ancienne pour rétrocompatibilité
            if (payloadObj.Signature != expectedSignature)
            {
                var dataToSignLegacy = payloadObj.Challenge ?? string.Empty;
                var expectedSignatureLegacy = ComputeHMAC(_hmacKey, dataToSignLegacy);
                
                if (payloadObj.Signature != expectedSignatureLegacy)
                {
                    _logger.LogWarning("Signature ALTCHA invalide (ni nouveau ni ancien format)");
                    _logger.LogDebug("Signé reçu: {Received}, Attendu nouveau: {New}, Attendu ancien: {Legacy}", 
                        payloadObj.Signature?.Length > 16 ? payloadObj.Signature.Substring(0, 16) : payloadObj.Signature ?? "null", 
                        expectedSignature.Length > 16 ? expectedSignature.Substring(0, 16) : expectedSignature,
                        expectedSignatureLegacy.Length > 16 ? expectedSignatureLegacy.Substring(0, 16) : expectedSignatureLegacy);
                    return Task.FromResult(false);
                }
            }

            // Vérifier que le challenge n'a pas déjà été utilisé (protection replay attack)
            var cacheKey = $"{CACHE_PREFIX}{payloadObj.Challenge}";
            if (_cache.TryGetValue(cacheKey, out _))
            {
                var challengePreview = payloadObj.Challenge?.Length > 16 ? payloadObj.Challenge.Substring(0, 16) : payloadObj.Challenge ?? "null";
                _logger.LogWarning("Challenge ALTCHA déjà utilisé (replay attack détecté): {Challenge}", challengePreview);
                return Task.FromResult(false);
            }

            // Vérifier que le nombre est valide
            var challengeString = $"{payloadObj.Salt}{payloadObj.Number}";
            var computedChallenge = ComputeSHA256(challengeString);
            
            if (computedChallenge != payloadObj.Challenge)
            {
                _logger.LogWarning("Challenge ALTCHA non résolu correctement");
                return Task.FromResult(false);
            }

            // Marquer le challenge comme utilisé (expiration: 10 minutes pour être sûr)
            _cache.Set(cacheKey, true, TimeSpan.FromMinutes(10));
            
            isValid = true;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Erreur lors de la validation du payload ALTCHA");
        }

        return Task.FromResult(isValid);
    }

    private static string ComputeSHA256(string input)
    {
        var bytes = Encoding.UTF8.GetBytes(input);
        var hash = SHA256.HashData(bytes);
        return Convert.ToHexString(hash).ToLowerInvariant();
    }

    private static string ComputeHMAC(string key, string message)
    {
        var keyBytes = Encoding.UTF8.GetBytes(key);
        var messageBytes = Encoding.UTF8.GetBytes(message);
        
        using var hmac = new HMACSHA256(keyBytes);
        var hash = hmac.ComputeHash(messageBytes);
        return Convert.ToHexString(hash).ToLowerInvariant();
    }

    private static string GenerateRandomSalt()
    {
        var bytes = new byte[16];
        RandomNumberGenerator.Fill(bytes);
        return Convert.ToHexString(bytes).ToLowerInvariant();
    }

    private static string GenerateRandomKey()
    {
        var bytes = new byte[32];
        RandomNumberGenerator.Fill(bytes);
        return Convert.ToHexString(bytes).ToLowerInvariant();
    }
}

public class AltchaChallenge
{
    public string Algorithm { get; set; } = "SHA-256";
    public string Challenge { get; set; } = string.Empty;
    public int MaxNumber { get; set; }
    public string Salt { get; set; } = string.Empty;
    public string Signature { get; set; } = string.Empty;
    public long ExpiresAt { get; set; }
}

public class AltchaPayload
{
    [JsonPropertyName("algorithm")]
    public string Algorithm { get; set; } = string.Empty;
    
    [JsonPropertyName("challenge")]
    public string Challenge { get; set; } = string.Empty;
    
    [JsonPropertyName("number")]
    public int Number { get; set; }
    
    [JsonPropertyName("salt")]
    public string Salt { get; set; } = string.Empty;
    
    [JsonPropertyName("signature")]
    public string Signature { get; set; } = string.Empty;
    
    [JsonPropertyName("expiresAt")]
    public long ExpiresAt { get; set; }
}
