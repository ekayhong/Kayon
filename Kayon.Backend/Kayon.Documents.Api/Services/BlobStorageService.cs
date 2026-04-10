using Azure.Storage.Blobs;
using Azure.Storage.Blobs.Models;

namespace Kayon.Documents.Api.Services;

public interface IBlobStorageService
{
    Task<string> UploadHtmlTemplateAsync(string agencyId, string fileName, Stream fileStream);
    Task<string> DownloadHtmlTemplateAsync(string blobUrl);
    Task<bool> DeleteHtmlTemplateAsync(string blobUrl);
}

public class BlobStorageService : IBlobStorageService
{
    private readonly BlobServiceClient _blobServiceClient;
    private readonly ILogger<BlobStorageService> _logger;
    private const string ContainerName = "document-templates";

    public BlobStorageService(
        BlobServiceClient blobServiceClient,
        ILogger<BlobStorageService> logger)
    {
        _blobServiceClient = blobServiceClient;
        _logger = logger;
    }

    /// <summary>
    /// Upload un template HTML vers Azure Blob Storage
    /// Path: document-templates/{agencyId}/{fileName}
    /// </summary>
    public async Task<string> UploadHtmlTemplateAsync(string agencyId, string fileName, Stream fileStream)
    {
        try
        {
            var containerClient = _blobServiceClient.GetBlobContainerClient(ContainerName);
            
            // Créer le container s'il n'existe pas
            await containerClient.CreateIfNotExistsAsync(PublicAccessType.None);

            // Blob path: {agencyId}/{templateId}.html
            var blobName = $"{agencyId}/{fileName}";
            var blobClient = containerClient.GetBlobClient(blobName);

            // Upload avec metadata
            var blobHttpHeaders = new BlobHttpHeaders
            {
                ContentType = "text/html"
            };

            await blobClient.UploadAsync(fileStream, new BlobUploadOptions
            {
                HttpHeaders = blobHttpHeaders
            });

            _logger.LogInformation("HTML template uploaded to blob: {BlobName}", blobName);

            return blobClient.Uri.ToString();
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to upload HTML template to blob storage");
            throw new InvalidOperationException("Failed to upload template to storage", ex);
        }
    }

    /// <summary>
    /// Télécharge le contenu HTML depuis Blob Storage
    /// </summary>
    public async Task<string> DownloadHtmlTemplateAsync(string blobUrl)
    {
        try
        {
            var blobClient = ResolveBlobClient(blobUrl);
            var response = await blobClient.DownloadContentAsync();
            
            return response.Value.Content.ToString();
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to download HTML template from blob: {BlobUrl}", blobUrl);
            throw new InvalidOperationException("Failed to download template from storage", ex);
        }
    }

    /// <summary>
    /// Supprime un template HTML du Blob Storage
    /// </summary>
    public async Task<bool> DeleteHtmlTemplateAsync(string blobUrl)
    {
        try
        {
            var blobClient = ResolveBlobClient(blobUrl);
            var result = await blobClient.DeleteIfExistsAsync();
            
            if (result.Value)
            {
                _logger.LogInformation("Deleted blob: {BlobUrl}", blobUrl);
            }

            return result.Value;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to delete blob: {BlobUrl}", blobUrl);
            throw new InvalidOperationException("Failed to delete template from storage", ex);
        }
    }

    private BlobClient ResolveBlobClient(string blobUrl)
    {
        if (!Uri.TryCreate(blobUrl, UriKind.Absolute, out var uri))
        {
            throw new InvalidOperationException($"Invalid blob url: {blobUrl}");
        }

        var path = uri.AbsolutePath.Trim('/');

        // Supported formats:
        // 1) /{container}/{blobPath}
        // 2) /documents/{container}/{blobPath}
        var segments = path.Split('/', StringSplitOptions.RemoveEmptyEntries);
        if (segments.Length < 2)
        {
            throw new InvalidOperationException($"Invalid blob path in url: {blobUrl}");
        }

        var startIndex = string.Equals(segments[0], "documents", StringComparison.OrdinalIgnoreCase)
            ? 1
            : 0;

        if (segments.Length < startIndex + 2)
        {
            throw new InvalidOperationException($"Invalid blob path in url: {blobUrl}");
        }

        var containerName = segments[startIndex];
        var blobName = string.Join('/', segments.Skip(startIndex + 1));

        var containerClient = _blobServiceClient.GetBlobContainerClient(containerName);
        return containerClient.GetBlobClient(blobName);
    }
}
