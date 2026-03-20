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
            var blobClient = new BlobClient(new Uri(blobUrl));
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
            var blobClient = new BlobClient(new Uri(blobUrl));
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
}
