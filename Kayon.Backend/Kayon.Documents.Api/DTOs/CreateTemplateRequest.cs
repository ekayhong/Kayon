using Kayon.Documents.Api.Models;

namespace Kayon.Documents.Api.DTOs;

/// <summary>
/// Requête pour créer / uploader un template
/// </summary>
public class CreateTemplateRequest
{
    /// <summary>
    /// Nom du template
    /// Exemple: "Affiche Vitrine"
    /// </summary>
    public string Name { get; set; } = string.Empty;

    /// <summary>
    /// Description (optionnel)
    /// </summary>
    public string? Description { get; set; }

    /// <summary>
    /// Type: poster, contract, mandate, invoice, etc.
    /// </summary>
    public string Type { get; set; } = "poster";

    /// <summary>
    /// Categorie du template
    /// </summary>
    public DocumentTemplateCategory Category { get; set; } = DocumentTemplateCategory.Mandats;

    /// <summary>
    /// Type de bien compatible (optionnel).
    /// Null = compatible avec tous les types de biens.
    /// </summary>
    public string? PropertyType { get; set; }

    /// <summary>
    /// Type de transaction compatible (optionnel).
    /// Null = compatible avec tous les types de transactions.
    /// </summary>
    public string? TransactionType { get; set; }

    /// <summary>
    /// Variables disponibles dans ce template
    /// Format: [{ "name": "property.title", "type": "string", ... }]
    /// </summary>
    public List<TemplateVariableInput> Variables { get; set; } = new();
}

/// <summary>
/// Input pour une variable de template
/// </summary>
public class TemplateVariableInput
{
    /// <summary>
    /// Nom de la variable (ex: property.title)
    /// </summary>
    public string Name { get; set; } = string.Empty;

    /// <summary>
    /// Type (string, number, date, image, list)
    /// </summary>
    public string Type { get; set; } = "string";

    /// <summary>
    /// Description pour l'agence
    /// </summary>
    public string Description { get; set; } = string.Empty;

    /// <summary>
    /// Requis?
    /// </summary>
    public bool Required { get; set; } = true;

    /// <summary>
    /// Exemple de valeur
    /// </summary>
    public string? Example { get; set; }
}
