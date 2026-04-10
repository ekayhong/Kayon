namespace Kayon.Documents.Api.DTOs;

/// <summary>
/// Requête pour générer un document à partir d'un template
/// </summary>
public class GenerateDocumentRequest
{
    /// <summary>
    /// ID du template à utiliser
    /// </summary>
    public string TemplateId { get; set; } = string.Empty;

    /// <summary>
    /// ID du bien immobilier (optionnel)
    /// </summary>
    public string? PropertyId { get; set; }

    /// <summary>
    /// ID du propriétaire (optionnel)
    /// </summary>
    public string? OwnerId { get; set; }

    /// <summary>
    /// Données pour remplacer les tags du template
    /// Format: {
    ///   "property": { "title": "Studio 75001", "price": 150000, ... },
    ///   "owner": { "name": "Jean Dupont", "email": "jean@example.com" },
    ///   "agency": { ... },
    ///   ...
    /// }
    /// </summary>
    public Dictionary<string, object?> Data { get; set; } = new();

    /// <summary>
    /// Nom du fichier PDF généré
    /// Si vide, généré automatiquement
    /// </summary>
    public string? OutputFileName { get; set; }
}
