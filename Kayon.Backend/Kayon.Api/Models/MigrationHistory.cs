using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace Kayon.Api.Models;

/// <summary>
/// Enregistrement d'une migration MongoDB exécutée
/// Similaire à __EFMigrationsHistory dans Entity Framework
/// </summary>
public class MigrationHistory
{
    /// <summary>
    /// ID unique
    /// </summary>
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string Id { get; set; } = string.Empty;

    /// <summary>
    /// Nom/identifiant unique de la migration
    /// Ex: "20260203_MigrateUserAgencies"
    /// </summary>
    [BsonElement("name")]
    public string Name { get; set; } = string.Empty;

    /// <summary>
    /// Date d'exécution
    /// </summary>
    [BsonElement("appliedAt")]
    public DateTime AppliedAt { get; set; } = DateTime.UtcNow;

    /// <summary>
    /// Durée d'exécution en millisecondes
    /// </summary>
    [BsonElement("durationMs")]
    public long DurationMs { get; set; }

    /// <summary>
    /// Status: Success, Error, Skipped
    /// </summary>
    [BsonElement("status")]
    public string Status { get; set; } = "Success"; // Success, Error, Skipped

    /// <summary>
    /// Message d'erreur ou information additionnelle
    /// </summary>
    [BsonElement("message")]
    public string? Message { get; set; }

    /// <summary>
    /// Nombre d'éléments affectés/traités
    /// </summary>
    [BsonElement("itemsProcessed")]
    public int ItemsProcessed { get; set; }
}
