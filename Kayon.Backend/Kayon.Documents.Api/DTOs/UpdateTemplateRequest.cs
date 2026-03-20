using Kayon.Documents.Api.Models;

namespace Kayon.Documents.Api.DTOs;

/// <summary>
/// Requete pour mettre a jour un template
/// </summary>
public class UpdateTemplateRequest
{
    /// <summary>
    /// Nom du template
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
}
