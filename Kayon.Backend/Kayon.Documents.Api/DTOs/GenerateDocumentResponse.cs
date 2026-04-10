namespace Kayon.Documents.Api.DTOs;

/// <summary>
/// Réponse après génération d'un document
/// </summary>
public class GenerateDocumentResponse
{
    /// <summary>
    /// ID du document généré
    /// </summary>
    public string DocumentId { get; set; } = string.Empty;

    /// <summary>
    /// Statut: success, failed
    /// </summary>
    public string Status { get; set; } = string.Empty;

    /// <summary>
    /// URL d'accès au PDF généré
    /// </summary>
    public string? FileUrl { get; set; }

    /// <summary>
    /// Message d'erreur si applicable
    /// </summary>
    public string? ErrorMessage { get; set; }

    /// <summary>
    /// Nom du fichier généré
    /// </summary>
    public string? FileName { get; set; }

    /// <summary>
    /// Taille du fichier en bytes
    /// </summary>
    public long FileSize { get; set; }
}
