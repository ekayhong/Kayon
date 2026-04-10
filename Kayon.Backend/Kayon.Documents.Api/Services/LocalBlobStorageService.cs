using Kayon.Documents.Api.Configurations;
using Microsoft.Extensions.Options;

namespace Kayon.Documents.Api.Services;

public class LocalBlobStorageService : IBlobStorageService
{
    private readonly StorageSettings _settings;
    private readonly ILogger<LocalBlobStorageService> _logger;

    public LocalBlobStorageService(
        IOptions<StorageSettings> settings,
        ILogger<LocalBlobStorageService> logger)
    {
        _settings = settings.Value;
        _logger = logger;
    }

    public async Task<string> UploadHtmlTemplateAsync(string agencyId, string fileName, Stream fileStream)
    {
        try
        {
            var relativePath = BuildRelativePath(agencyId, fileName);
            var fullPath = Path.Combine(_settings.LocalRootPath, relativePath);
            var directory = Path.GetDirectoryName(fullPath);

            if (!string.IsNullOrEmpty(directory))
            {
                Directory.CreateDirectory(directory);
            }

            if (fileStream.CanSeek)
            {
                fileStream.Position = 0;
            }

            await using var output = File.Create(fullPath);
            await fileStream.CopyToAsync(output);

            var publicUrl = BuildPublicUrl(relativePath);

            _logger.LogInformation(
                "HTML template saved locally: {RelativePath} -> {PublicUrl}",
                relativePath,
                publicUrl);

            return publicUrl;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to save HTML template locally");
            throw new InvalidOperationException("Failed to upload template to local storage", ex);
        }
    }

    public async Task<string> DownloadHtmlTemplateAsync(string blobUrl)
    {
        try
        {
            var relativePath = ExtractRelativePath(blobUrl);
            var fullPath = Path.Combine(_settings.LocalRootPath, relativePath);

            if (!File.Exists(fullPath))
            {
                throw new FileNotFoundException($"Template not found: {fullPath}");
            }

            return await File.ReadAllTextAsync(fullPath);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to read HTML template from local storage: {BlobUrl}", blobUrl);
            throw new InvalidOperationException("Failed to download template from local storage", ex);
        }
    }

    public async Task<bool> DeleteHtmlTemplateAsync(string blobUrl)
    {
        try
        {
            var relativePath = ExtractRelativePath(blobUrl);
            var fullPath = Path.Combine(_settings.LocalRootPath, relativePath);

            if (!File.Exists(fullPath))
            {
                return false;
            }

            await Task.Run(() => File.Delete(fullPath));
            _logger.LogInformation("Deleted local template: {RelativePath}", relativePath);
            return true;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to delete HTML template from local storage: {BlobUrl}", blobUrl);
            throw new InvalidOperationException("Failed to delete template from local storage", ex);
        }
    }

    private string BuildRelativePath(string agencyId, string fileName)
    {
        var container = _settings.AzureContainer?.Trim('/') ?? "document-templates";
        var combined = Path.Combine(container, agencyId, fileName);
        return combined.Replace("\\", "/");
    }

    private string BuildPublicUrl(string relativePath)
    {
        return $"{_settings.PublicBaseUrl.TrimEnd('/')}/{relativePath.TrimStart('/')}";
    }

    private static string ExtractRelativePath(string blobUrl)
    {
        var path = blobUrl;
        if (Uri.TryCreate(blobUrl, UriKind.Absolute, out var uri))
        {
            path = uri.AbsolutePath;
        }

        path = Uri.UnescapeDataString(path);
        path = path.TrimStart('/');
        if (path.StartsWith("documents/", StringComparison.OrdinalIgnoreCase))
        {
            path = path.Substring("documents/".Length);
        }

        return path.Replace("\\", "/");
    }
}
