using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace Kayon.Documents.Api.Models;

/// <summary>
/// Variable représentée dans un template document
/// Exemple: {{property.title}}, {{owner.email}}, {{agency.logo}}
/// </summary>
[BsonIgnoreExtraElements]
public class TemplateVariable
{
    /// <summary>
    /// Nom de la variable (identifiant unique dans le template)
    /// Format: objet.propriété (ex: property.title, owner.email)
    /// </summary>
    [BsonElement("name")]
    public string Name { get; set; } = string.Empty;

    /// <summary>
    /// Type de la variable (string, number, date, image, list, etc.)
    /// </summary>
    [BsonElement("type")]
    public string Type { get; set; } = "string";

    /// <summary>
    /// Description pour l'utilisateur
    /// Exemple: "Titre du bien immobilier"
    /// </summary>
    [BsonElement("description")]
    public string Description { get; set; } = string.Empty;

    /// <summary>
    /// Indique si la variable est obligatoire
    /// </summary>
    [BsonElement("required")]
    public bool Required { get; set; } = true;

    /// <summary>
    /// Exemple de valeur pour guide utilisateur
    /// </summary>
    [BsonElement("example")]
    public string? Example { get; set; }
}

/// <summary>
/// Modèle de document (template) storé en base MongoDB
/// Représente un template DOCX personnalisable par une agence
/// </summary>
[BsonIgnoreExtraElements]
public class DocumentTemplate
{
    /// <summary>
    /// Identifiant MongoDB unique
    /// </summary>
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? Id { get; set; }

    /// <summary>
    /// Identifiant de l'agence (multitenancy)
    /// Null pour les templates globaux.
    /// </summary>
    [BsonElement("agencyId")]
    [BsonRepresentation(BsonType.ObjectId)]
    [BsonIgnoreIfNull]
    public string? AgencyId { get; set; }

    /// <summary>
    /// Indique si le template est global (disponible pour toutes les agences)
    /// Les templates globaux ont AgencyId vide ou null.
    /// </summary>
    [BsonElement("isGlobal")]
    public bool IsGlobal { get; set; } = false;

    /// <summary>
    /// Nom du template (affiché dans la liste)
    /// Exemple: "Affiche Vitrine Immobilière", "Acte de Vente"
    /// </summary>
    [BsonElement("name")]
    public string Name { get; set; } = string.Empty;

    /// <summary>
    /// Description du template (optionnel)
    /// </summary>
    [BsonElement("description")]
    public string? Description { get; set; }

    /// <summary>
    /// Type de template (poster, contract, mandate, invoice, etc.)
    /// </summary>
    [BsonElement("type")]
    public string Type { get; set; } = "poster";

    /// <summary>
    /// Categorie du template
    /// </summary>
    [BsonElement("category")]
    [BsonRepresentation(BsonType.String)]
    public DocumentTemplateCategory Category { get; set; } = DocumentTemplateCategory.Mandats;

    /// <summary>
    /// URL du template HTML stocké dans Azure Blob Storage
    /// Exemple: https://kayonstorage.blob.core.windows.net/templates/agency_123/template_456.html
    /// </summary>
    [BsonElement("htmlUrl")]
    public string HtmlUrl { get; set; } = string.Empty;

    /// <summary>
    /// Taille du fichier HTML en bytes
    /// </summary>
    [BsonElement("fileSize")]
    public long FileSize { get; set; }

    /// <summary>
    /// Liste des variables utilisées dans ce template
    /// Utile pour validation et guide utilisateur
    /// </summary>
    [BsonElement("variables")]
    public List<TemplateVariable> Variables { get; set; } = new();

    /// <summary>
    /// Id utilisateur qui a créé le template
    /// </summary>
    [BsonElement("createdBy")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? CreatedBy { get; set; }

    /// <summary>
    /// Date de création (UTC)
    /// </summary>
    [BsonElement("createdAt")]
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    /// <summary>
    /// Dernière date de modification (UTC)
    /// </summary>
    [BsonElement("updatedAt")]
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    /// <summary>
    /// Version du template (pour suivi des révisions)
    /// </summary>
    [BsonElement("version")]
    public int Version { get; set; } = 1;

    /// <summary>
    /// Flag d'activation/désactivation
    /// </summary>
    [BsonElement("isActive")]
    public bool IsActive { get; set; } = true;

    /// <summary>
    /// Normalise et valide la cohérence IsGlobal/AgencyId.
    /// - Si global: AgencyId est forcé à null.
    /// - Si non global: AgencyId est obligatoire.
    /// </summary>
    public void NormalizeAndValidateScope()
    {
        if (IsGlobal)
        {
            AgencyId = null;
            return;
        }

        if (string.IsNullOrWhiteSpace(AgencyId))
        {
            throw new InvalidOperationException("AgencyId is required when IsGlobal is false.");
        }

        AgencyId = AgencyId.Trim();
    }
}
