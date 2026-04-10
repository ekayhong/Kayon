using System;
using System.IO;
using System.Threading;
using System.Threading.Tasks;
using Azure.Storage.Blobs;
using Azure.Storage.Blobs.Models;
using Azure.Storage.Sas;
using Kayon.Api.Configurations;
using Microsoft.Extensions.Options;

namespace Kayon.Api.Services;

public class AzureBlobFileStorage : IFileStorage
{
    private readonly StorageSettings _settings;
    private readonly BlobContainerClient _container;

    public AzureBlobFileStorage(IOptions<StorageSettings> options)
    {
        _settings = options.Value;
        if (string.IsNullOrWhiteSpace(_settings.AzureConnectionString))
        {
            throw new InvalidOperationException("AzureConnectionString is required for AzureBlob provider.");
        }
        if (string.IsNullOrWhiteSpace(_settings.AzureContainer))
        {
            throw new InvalidOperationException("AzureContainer is required for AzureBlob provider.");
        }

        _container = new BlobContainerClient(_settings.AzureConnectionString, _settings.AzureContainer);
        _container.CreateIfNotExistsAsync(PublicAccessType.None).GetAwaiter().GetResult();
    }

    public Task<string> SaveAsync(
        string relativePath,
        Stream content,
        string contentType,
        CancellationToken cancellationToken)
    {
        var blobName = NormalizeBlobName(relativePath);
        var blobClient = _container.GetBlobClient(blobName);
        var headers = new BlobHttpHeaders { ContentType = contentType };

        return UploadAndReturnUrlAsync(blobClient, content, headers, cancellationToken);
    }

    public Task DeleteByUrlAsync(string url, CancellationToken cancellationToken)
    {
        if (string.IsNullOrWhiteSpace(url)) return Task.CompletedTask;
        var blobName = TryGetBlobName(url);
        if (string.IsNullOrWhiteSpace(blobName)) return Task.CompletedTask;

        var blobClient = _container.GetBlobClient(blobName);
        return blobClient.DeleteIfExistsAsync(cancellationToken: cancellationToken);
    }

    private async Task<string> UploadAndReturnUrlAsync(
        BlobClient blobClient,
        Stream content,
        BlobHttpHeaders headers,
        CancellationToken cancellationToken)
    {
        await blobClient.UploadAsync(content, new BlobUploadOptions
        {
            HttpHeaders = headers
        }, cancellationToken);

        if (blobClient.CanGenerateSasUri)
        {
            var sasBuilder = new BlobSasBuilder
            {
                BlobContainerName = blobClient.BlobContainerName,
                BlobName = blobClient.Name,
                Resource = "b",
                StartsOn = DateTimeOffset.UtcNow.AddMinutes(-5),
                ExpiresOn = DateTimeOffset.UtcNow.AddYears(5)
            };
            sasBuilder.SetPermissions(BlobSasPermissions.Read);

            return blobClient.GenerateSasUri(sasBuilder).ToString();
        }

        var baseUrl = _settings.PublicBaseUrl?.TrimEnd('/');
        if (!string.IsNullOrWhiteSpace(baseUrl))
        {
            return $"{baseUrl}/{_settings.AzureContainer.TrimEnd('/')}/{blobClient.Name}";
        }

        return blobClient.Uri.ToString();
    }

    private static string NormalizeBlobName(string relativePath)
    {
        return relativePath.Replace('\\', '/').TrimStart('/');
    }

    private string? TryGetBlobName(string url)
    {
        var baseUrl = _settings.PublicBaseUrl?.TrimEnd('/');
        if (!string.IsNullOrWhiteSpace(baseUrl) && url.StartsWith(baseUrl, StringComparison.OrdinalIgnoreCase))
        {
            return url[baseUrl.Length..].TrimStart('/');
        }

        if (!Uri.TryCreate(url, UriKind.Absolute, out var uri)) return null;
        var path = uri.AbsolutePath.TrimStart('/');

        if (path.StartsWith(_settings.AzureContainer + "/", StringComparison.OrdinalIgnoreCase))
        {
            return path[(_settings.AzureContainer.Length + 1)..];
        }

        return null;
    }
}
