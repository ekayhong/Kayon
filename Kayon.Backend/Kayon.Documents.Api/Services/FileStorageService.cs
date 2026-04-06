using Kayon.Documents.Api.Configurations;
using Microsoft.Extensions.Options;
using Microsoft.AspNetCore.Http;

namespace Kayon.Documents.Api.Services;

/// <summary>
/// Service pour stocker les fichiers (templates et PDFs)
/// Support: Local ou Azure Blob Storage
/// </summary>
public interface IFileStorageService
{
    /// <summary>
    /// Sauvegarde un fichier et retourne l'URL publique
    /// </summary>
    Task<string> SaveFileAsync(string sourceFilePath, string destinationPath);

    /// <summary>
    /// Récupère un fichier pour lecture/téléchargement
    /// </summary>
    Task<byte[]> ReadFileAsync(string filePath);

    /// <summary>
    /// Supprime un fichier
    /// </summary>
    Task<bool> DeleteFileAsync(string filePath);

    /// <summary>
    /// Retourne l'URL publique d'un fichier
    /// </summary>
    string GetPublicUrl(string filePath);
}

/// <summary>
/// Implémentation locale (stockage sur le disque du serveur)
/// Idéale pour développement et petits déploiements
/// </summary>
public class LocalFileStorageService : IFileStorageService
{
    private readonly StorageSettings _settings;
    private readonly ILogger<LocalFileStorageService> _logger;
    private readonly IHttpContextAccessor _httpContextAccessor;

    public LocalFileStorageService(
        IOptions<StorageSettings> settings,
        ILogger<LocalFileStorageService> logger,
        IHttpContextAccessor httpContextAccessor)
    {
        _settings = settings.Value;
        _logger = logger;
        _httpContextAccessor = httpContextAccessor;
    }

    /// <summary>
    /// Sauvegarde un fichier en local
    /// </summary>
    public async Task<string> SaveFileAsync(string sourceFilePath, string destinationPath)
    {
        try
        {
            if (!File.Exists(sourceFilePath))
                throw new FileNotFoundException($"Source file not found: {sourceFilePath}");

            var fullPath = Path.Combine(_settings.LocalRootPath, destinationPath);
            var directory = Path.GetDirectoryName(fullPath);

            if (!string.IsNullOrEmpty(directory))
                Directory.CreateDirectory(directory);

            await Task.Run(() => File.Copy(sourceFilePath, fullPath, overwrite: true));

            var publicUrl = GetPublicUrl(destinationPath);

            _logger.LogInformation(
                "File saved locally: {DestinationPath} -> {PublicUrl}",
                destinationPath,
                publicUrl);

            return publicUrl;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error saving file locally: {DestinationPath}", destinationPath);
            throw;
        }
    }

    /// <summary>
    /// Lit un fichier stocké localement
    /// </summary>
    public async Task<byte[]> ReadFileAsync(string filePath)
    {
        try
        {
            var fullPath = Path.Combine(_settings.LocalRootPath, filePath);

            if (!File.Exists(fullPath))
                throw new FileNotFoundException($"File not found: {fullPath}");

            return await File.ReadAllBytesAsync(fullPath);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error reading file: {FilePath}", filePath);
            throw;
        }
    }

    /// <summary>
    /// Supprime un fichier local
    /// </summary>
    public async Task<bool> DeleteFileAsync(string filePath)
    {
        try
        {
            var fullPath = Path.Combine(_settings.LocalRootPath, filePath);

            if (File.Exists(fullPath))
            {
                await Task.Run(() => File.Delete(fullPath));
                _logger.LogInformation("File deleted: {FilePath}", filePath);
                return true;
            }

            return false;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error deleting file: {FilePath}", filePath);
            throw;
        }
    }

    /// <summary>
    /// Retourne l'URL publique d'un fichier
    /// </summary>
    public string GetPublicUrl(string filePath)
    {
        var sanitizedPath = filePath.Replace("\\", "/");

        var baseUrl = ResolvePublicBaseUrl();
        var baseHasDocumentsSegment = baseUrl.TrimEnd('/').EndsWith("/documents", StringComparison.OrdinalIgnoreCase);
        if (baseHasDocumentsSegment && sanitizedPath.StartsWith("documents/", StringComparison.OrdinalIgnoreCase))
        {
            sanitizedPath = sanitizedPath.Substring("documents/".Length);
        }

        return $"{baseUrl.TrimEnd('/')}/{sanitizedPath.TrimStart('/')}";
    }

    private string ResolvePublicBaseUrl()
    {
        var configuredBaseUrl = (_settings.PublicBaseUrl ?? string.Empty).Trim();

        // If configured value targets localhost, prefer the incoming request host/scheme.
        if (!IsLocalhostUrl(configuredBaseUrl))
        {
            return configuredBaseUrl;
        }

        var httpContext = _httpContextAccessor.HttpContext;
        if (httpContext == null)
        {
            return configuredBaseUrl;
        }

        var request = httpContext.Request;
        var forwardedProto = request.Headers["X-Forwarded-Proto"].FirstOrDefault();
        var forwardedHost = request.Headers["X-Forwarded-Host"].FirstOrDefault();

        var scheme = string.IsNullOrWhiteSpace(forwardedProto) ? request.Scheme : forwardedProto;
        var host = string.IsNullOrWhiteSpace(forwardedHost) ? request.Host.Value : forwardedHost;

        if (string.IsNullOrWhiteSpace(host))
        {
            return configuredBaseUrl;
        }

        return $"{scheme}://{host}/documents";
    }

    private static bool IsLocalhostUrl(string url)
    {
        if (string.IsNullOrWhiteSpace(url))
        {
            return true;
        }

        if (!Uri.TryCreate(url, UriKind.Absolute, out var uri))
        {
            return true;
        }

        var host = uri.Host;
        return host.Equals("localhost", StringComparison.OrdinalIgnoreCase)
            || host.Equals("127.0.0.1", StringComparison.OrdinalIgnoreCase)
            || host.Equals("::1", StringComparison.OrdinalIgnoreCase);
    }
}
