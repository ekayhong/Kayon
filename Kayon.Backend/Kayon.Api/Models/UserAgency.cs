using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace Kayon.Api.Models;

/// <summary>
/// Représente l'association entre un utilisateur et une agence
/// Permet à un utilisateur d'appartenir à plusieurs agences avec des rôles différents
/// </summary>
[BsonIgnoreExtraElements]
public class UserAgency
{
    /// <summary>
    /// Identifiant unique de l'association
    /// </summary>
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string Id { get; set; } = string.Empty;

    /// <summary>
    /// Référence vers l'utilisateur
    /// </summary>
    [BsonElement("userId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string UserId { get; set; } = string.Empty;

    /// <summary>
    /// Référence vers l'agence
    /// </summary>
    [BsonElement("agencyId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string AgencyId { get; set; } = string.Empty;

    /// <summary>
    /// Rôle de l'utilisateur dans cette agence spécifique
    /// Peut différer de son rôle global dans l'application
    /// </summary>
    [BsonElement("role")]
    public UserRole Role { get; set; } = UserRole.Secretary;

    /// <summary>
    /// Date d'adhésion à l'agence
    /// Utile pour l'audit et les statistiques
    /// </summary>
    [BsonElement("joinedAt")]
    public DateTime JoinedAt { get; set; } = DateTime.UtcNow;

    /// <summary>
    /// Date de départ (si l'utilisateur a quitté l'agence)
    /// Null si actuellement actif
    /// </summary>
    [BsonElement("leftAt")]
    public DateTime? LeftAt { get; set; }

    /// <summary>
    /// Indique si cette association est active
    /// False si l'utilisateur a quitté l'agence
    /// </summary>
    [BsonElement("isActive")]
    public bool IsActive { get; set; } = true;

    /// <summary>
    /// Notes ou commentaires sur cette association (optionnel)
    /// Ex: "En charge de la région Île-de-France"
    /// </summary>
    [BsonElement("notes")]
    public string? Notes { get; set; }
}
