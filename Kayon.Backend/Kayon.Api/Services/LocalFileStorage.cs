using System;
using System.IO;
using System.Threading;
using System.Threading.Tasks;
using Kayon.Api.Configurations;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;

namespace Kayon.Api.Services;

public class LocalFileStorage : IFileStorage
{
    private readonly StorageSettings _settings;
    private readonly ILogger<LocalFileStorage> _logger;

    public LocalFileStorage(IOptions<StorageSettings> options, ILogger<LocalFileStorage> logger)
    {
        _settings = options.Value;
        _logger = logger;
    }

    public async Task<string> SaveAsync(
        string relativePath,
        Stream content,
        string contentType,
        CancellationToken cancellationToken)
    {
        try
        {
            var rootPath = _settings.LocalRootPath;
            if (string.IsNullOrWhiteSpace(rootPath))
            {
                throw new InvalidOperationException("LocalRootPath is not configured");
            }

            Directory.CreateDirectory(rootPath);

            var safeRelativePath = relativePath.Replace('\\', '/').Replace('\u005c', '/').TrimStart('/');
            var pathParts = safeRelativePath.Split('/');
            var fullPath = rootPath;
            
            foreach (var part in pathParts)
            {
                fullPath = Path.Combine(fullPath, part);
            }
            
            var directory = Path.GetDirectoryName(fullPath);
            if (!string.IsNullOrEmpty(directory))
            {
                Directory.CreateDirectory(directory);
            }

            await using var fileStream = new FileStream(fullPath, FileMode.Create, FileAccess.Write);
            await content.CopyToAsync(fileStream, cancellationToken);

            _logger.LogInformation($"File saved successfully to {fullPath}");
            return BuildPublicUrl(safeRelativePath);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, $"Error saving file {relativePath}: {ex.Message}");
            throw;
        }
    }

    public Task DeleteByUrlAsync(string url, CancellationToken cancellationToken)
    {
        if (string.IsNullOrWhiteSpace(url)) return Task.CompletedTask;

        var baseUrl = _settings.PublicBaseUrl?.TrimEnd('/') ?? string.Empty;
        if (!string.IsNullOrEmpty(baseUrl) && url.StartsWith(baseUrl, StringComparison.OrdinalIgnoreCase))
        {
            var relativePath = url[baseUrl.Length..].TrimStart('/');
            var fullPath = Path.Combine(_settings.LocalRootPath, relativePath);
            if (File.Exists(fullPath))
            {
                File.Delete(fullPath);
            }
            return Task.CompletedTask;
        }

        _logger.LogWarning("Cannot delete file because URL does not match PublicBaseUrl: {Url}", url);
        return Task.CompletedTask;
    }

    private string BuildPublicUrl(string relativePath)
    {
        var baseUrl = _settings.PublicBaseUrl?.TrimEnd('/') ?? string.Empty;
        return string.IsNullOrEmpty(baseUrl)
            ? relativePath
            : $"{baseUrl}/{relativePath.Replace('\u005c', '/')}";
    }
}
