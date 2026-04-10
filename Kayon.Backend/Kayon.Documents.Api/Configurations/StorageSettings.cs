namespace Kayon.Documents.Api.Configurations;

/// <summary>
/// Configuration du stockage des fichiers
/// Support: Local ou Azure Blob Storage
/// </summary>
public class StorageSettings
{
    /// <summary>
    /// Provider: "Local" ou "AzureBlob"
    /// </summary>
    public string Provider { get; set; } = "Local";

    /// <summary>
    /// Chemin racine pour stockage local
    /// Exemple: /app/documents
    /// </summary>
    public string LocalRootPath { get; set; } = "documents";

    /// <summary>
    /// URL de base publique pour accéder aux fichiers
    /// Exemple: http://localhost:8080/documents
    /// </summary>
    public string PublicBaseUrl { get; set; } = "http://localhost:8080/documents";

    /// <summary>
    /// Connexion Azure Blob Storage
    /// Format: DefaultEndpointsProtocol=https;AccountName=...
    /// </summary>
    public string AzureBlobConnectionString { get; set; } = string.Empty;

    /// <summary>
    /// Container Azure Blob Storage pour les templates HTML
    /// </summary>
    public string AzureContainer { get; set; } = "document-templates";
}
