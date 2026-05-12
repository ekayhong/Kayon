// Configuration du stockage de fichiers (local ou cloud)

namespace Kayon.Api.Configurations;

public class StorageSettings
{
    public string Provider { get; set; } = "Local"; // Local | AzureBlob
    public string LocalRootPath { get; set; } = "uploads";
    public string PublicBaseUrl { get; set; } = "http://localhost:8080/uploads";

    // Azure Blob (prepare for later)
    public string AzureConnectionString { get; set; } = string.Empty;
    public string AzureContainer { get; set; } = "kayon-uploads";
}
