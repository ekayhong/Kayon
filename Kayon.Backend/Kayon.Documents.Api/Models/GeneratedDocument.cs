using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace Kayon.Documents.Api.Models;

/// <summary>
/// Documento généré à partir d'un template
/// Trace l'historique des documents générés
/// </summary>
[BsonIgnoreExtraElements]
public class GeneratedDocument
{
    /// <summary>
    /// Identifiant MongoDB unique
    /// </summary>
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? Id { get; set; }

    /// <summary>
    /// Identifiant de l'agence (multitenancy)
    /// </summary>
    [BsonElement("agencyId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string AgencyId { get; set; } = string.Empty;

    /// <summary>
    /// Identifiant du template utilisé
    /// </summary>
    [BsonElement("templateId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string TemplateId { get; set; } = string.Empty;

    /// <summary>
    /// Identifiant du bien immobilier (référence externe)
    /// </summary>
    [BsonElement("propertyId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? PropertyId { get; set; }

    /// <summary>
    /// Identifiant du propriétaire (référence externe)
    /// </summary>
    [BsonElement("ownerId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? OwnerId { get; set; }

    /// <summary>
    /// Identifiant de l'utilisateur qui a généré le document
    /// </summary>
    [BsonElement("generatedBy")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? GeneratedBy { get; set; }

    /// <summary>
    /// Nom du document généré
    /// Exemple: "Affiche_Vitrine_Studio_75001_2025-02-11.pdf"
    /// </summary>
    [BsonElement("name")]
    public string Name { get; set; } = string.Empty;

    /// <summary>
    /// Chemin du fichier PDF généré
    /// </summary>
    [BsonElement("fileUrl")]
    public string FileUrl { get; set; } = string.Empty;

    /// <summary>
    /// Taille du fichier PDF en bytes
    /// </summary>
    [BsonElement("fileSize")]
    public long FileSize { get; set; }

    /// <summary>
    /// Statut de génération: success, failed, processing
    /// </summary>
    [BsonElement("status")]
    public string Status { get; set; } = "success";

    /// <summary>
    /// Message d'erreur si la génération a échoué
    /// </summary>
    [BsonElement("errorMessage")]
    public string? ErrorMessage { get; set; }

    /// <summary>
    /// Données utilisées pour la génération (sérialisées en JSON)
    /// Utile pour audit et régénération
    /// </summary>
    [BsonElement("dataSnapshot")]
    public string DataSnapshot { get; set; } = "{}";

    /// <summary>
    /// Date de génération (UTC)
    /// </summary>
    [BsonElement("generatedAt")]
    public DateTime GeneratedAt { get; set; } = DateTime.UtcNow;

    /// <summary>
    /// Date d'expiration du document (optionnel)
    /// </summary>
    [BsonElement("expiresAt")]
    public DateTime? ExpiresAt { get; set; }

    /// <summary>
    /// Nombre de fois que le document a été téléchargé
    /// </summary>
    [BsonElement("downloadCount")]
    public int DownloadCount { get; set; } = 0;

    /// <summary>
    /// Dernier accès au document
    /// </summary>
    [BsonElement("lastAccessedAt")]
    public DateTime? LastAccessedAt { get; set; }
}
