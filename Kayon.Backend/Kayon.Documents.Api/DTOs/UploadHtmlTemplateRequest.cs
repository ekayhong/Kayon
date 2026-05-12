using Kayon.Documents.Api.Models;

namespace Kayon.Documents.Api.DTOs;

/// <summary>
/// Requête pour uploader un template HTML
/// Utilisé avec multipart/form-data
/// </summary>
public class UploadHtmlTemplateRequest
{
    /// <summary>
    /// Nom du template
    /// Exemple: "Affiche Vitrine Moderne"
    /// </summary>
    public string Name { get; set; } = string.Empty;

    /// <summary>
    /// Description optionnelle
    /// </summary>
    public string? Description { get; set; }

    /// <summary>
    /// Type de document (poster, contract, mandate, invoice)
    /// </summary>
    public string Type { get; set; } = "poster";

    /// <summary>
    /// Categorie du template
    /// </summary>
    public DocumentTemplateCategory Category { get; set; } = DocumentTemplateCategory.Mandats;

    /// <summary>
    /// Fichier HTML (uploadé via IFormFile)
    /// Note: Le fichier HTML lui-même est passé en tant que IFormFile
    /// </summary>
}

/// <summary>
/// Réponse après upload d'un template HTML
/// </summary>
public class UploadHtmlTemplateResponse
{
    /// <summary>
    /// ID du template créé
    /// </summary>
    public string TemplateId { get; set; } = string.Empty;

    /// <summary>
    /// Nom du template
    /// </summary>
    public string Name { get; set; } = string.Empty;

    /// <summary>
    /// Categorie du template
    /// </summary>
    public DocumentTemplateCategory Category { get; set; }

    /// <summary>
    /// URL du template HTML dans Blob Storage
    /// </summary>
    public string HtmlUrl { get; set; } = string.Empty;

    /// <summary>
    /// Variables détectées automatiquement dans le template
    /// </summary>
    public List<string> DetectedVariables { get; set; } = new();

    /// <summary>
    /// Warnings/erreurs de validation HTML
    /// </summary>
    public List<string> ValidationWarnings { get; set; } = new();

    /// <summary>
    /// Taille du fichier en bytes
    /// </summary>
    public long FileSizeBytes { get; set; }
}
