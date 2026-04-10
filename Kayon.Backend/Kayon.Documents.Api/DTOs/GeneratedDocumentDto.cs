namespace Kayon.Documents.Api.DTOs;

/// <summary>
/// DTO pour document généré (lecture)
/// </summary>
public class GeneratedDocumentDto
{
    /// <summary>
    /// ID unique du document généré
    /// </summary>
    public string? Id { get; set; }

    /// <summary>
    /// Nom du template utilisé
    /// </summary>
    public string TemplateName { get; set; } = string.Empty;

    /// <summary>
    /// Name du fichier PDF généré
    /// </summary>
    public string Name { get; set; } = string.Empty;

    /// <summary>
    /// URL d'accès au fichier PDF
    /// </summary>
    public string FileUrl { get; set; } = string.Empty;

    /// <summary>
    /// Taille du PDF en bytes
    /// </summary>
    public long FileSize { get; set; }

    /// <summary>
    /// Statut: success, failed, processing
    /// </summary>
    public string Status { get; set; } = string.Empty;

    /// <summary>
    /// Message d'erreur si applicable
    /// </summary>
    public string? ErrorMessage { get; set; }

    /// <summary>
    /// Généré par (userId)
    /// </summary>
    public string? GeneratedBy { get; set; }

    /// <summary>
    /// Date de génération
    /// </summary>
    public DateTime GeneratedAt { get; set; }

    /// <summary>
    /// Nombre de téléchargements
    /// </summary>
    public int DownloadCount { get; set; }
}
