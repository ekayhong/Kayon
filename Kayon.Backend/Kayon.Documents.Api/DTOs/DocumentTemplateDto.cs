using Kayon.Documents.Api.Models;

namespace Kayon.Documents.Api.DTOs;

/// <summary>
/// DTO pour variable de template (lecture)
/// </summary>
public class TemplateVariableDto
{
    /// <summary>
    /// Nom de la variable
    /// Exemple: property.title
    /// </summary>
    public string Name { get; set; } = string.Empty;

    /// <summary>
    /// Type (string, number, date, image, list)
    /// </summary>
    public string Type { get; set; } = string.Empty;

    /// <summary>
    /// Description pour l'utilisateur
    /// </summary>
    public string Description { get; set; } = string.Empty;

    /// <summary>
    /// Requis?
    /// </summary>
    public bool Required { get; set; }

    /// <summary>
    /// Exemple de valeur
    /// </summary>
    public string? Example { get; set; }
}

/// <summary>
/// DTO pour modèle de document (lecture)
/// </summary>
public class DocumentTemplateDto
{
    /// <summary>
    /// ID unique
    /// </summary>
    public string? Id { get; set; }

    /// <summary>
    /// Nom du template
    /// </summary>
    public string Name { get; set; } = string.Empty;

    /// <summary>
    /// Description
    /// </summary>
    public string? Description { get; set; }

    /// <summary>
    /// Type (poster, contract, mandate, etc.)
    /// </summary>
    public string Type { get; set; } = string.Empty;

    /// <summary>
    /// Categorie du template
    /// </summary>
    public DocumentTemplateCategory Category { get; set; }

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
    /// URL d'accès au fichier template
    /// </summary>
    public string FileUrl { get; set; } = string.Empty;

    /// <summary>
    /// Taille en bytes
    /// </summary>
    public long FileSize { get; set; }

    /// <summary>
    /// Liste des variables
    /// </summary>
    public List<TemplateVariableDto> Variables { get; set; } = new();

    /// <summary>
    /// Créé par (userId)
    /// </summary>
    public string? CreatedBy { get; set; }

    /// <summary>
    /// Date de création
    /// </summary>
    public DateTime CreatedAt { get; set; }

    /// <summary>
    /// Dernière modification
    /// </summary>
    public DateTime UpdatedAt { get; set; }

    /// <summary>
    /// Version du template
    /// </summary>
    public int Version { get; set; }

    /// <summary>
    /// Actif?
    /// </summary>
    public bool IsActive { get; set; }

    /// <summary>
    /// Template global disponible pour toutes les agences.
    /// </summary>
    public bool IsGlobal { get; set; }

    /// <summary>
    /// Agence propriétaire (null si global).
    /// </summary>
    public string? AgencyId { get; set; }
}
