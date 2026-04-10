// Modèle User pour MongoDB
// Représente un utilisateur de l'application (Admin, Commercial, Secrétaire)

using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;

namespace Kayon.Api.Models;

/// <summary>
/// Énumération des rôles utilisateur
/// Définit les différents types d'utilisateurs dans l'application
/// </summary>
public enum UserRole
{
    SuperAdmin,     // Accès plateforme global (Back Office uniquement)
    Administrator,  // Accès complet à toutes les fonctionnalités
    Commercial,     // Gestion des propriétés et contacts
    Secretary       // Accès limité, principalement consultation
}

/// <summary>
/// Énumération des thèmes d'interface
/// Permet à l'utilisateur de choisir l'apparence de l'application
/// </summary>
public enum ThemeMode
{
    System,  // Suit le thème du système (clair/sombre)
    Light,   // Thème clair forcé
    Dark     // Thème sombre forcé
}

/// <summary>
/// Modèle User - Représente un utilisateur dans MongoDB
/// MongoDB stocke ce modèle comme un document JSON dans la collection "users"
/// </summary>
public class User
{
    /// <summary>
    /// Identifiant unique MongoDB
    /// [BsonId] = indique que c'est la clé primaire
    /// [BsonRepresentation] = convertit automatiquement string to ObjectId
    /// ObjectId = type d'identifiant unique de MongoDB (12 bytes)
    /// </summary>
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string Id { get; set; } = string.Empty;

    /// <summary>
    /// Email de l'utilisateur (unique)
    /// Utilisé pour la connexion
    /// [BsonElement] = nom du champ dans MongoDB (optionnel si même nom)
    /// </summary>
    [BsonElement("email")]
    public string Email { get; set; } = string.Empty;

    /// <summary>
    /// Civility of the user (required)
    /// </summary>
    [BsonElement("civility")]
    [BsonRepresentation(BsonType.String)]
    public Civility Civility { get; set; }

    /// <summary>
    /// Mot de passe hashé avec BCrypt
    /// JAMAIS stocker le mot de passe en clair !
    /// BCrypt = algorithme de hachage sécurisé avec salt
    /// </summary>
    [BsonElement("passwordHash")]
    public string PasswordHash { get; set; } = string.Empty;

    /// <summary>
    /// Prénom de l'utilisateur
    /// </summary>
    [BsonElement("firstName")]
    public string FirstName { get; set; } = string.Empty;

    /// <summary>
    /// Nom de famille de l'utilisateur
    /// </summary>
    [BsonElement("lastName")]
    public string LastName { get; set; } = string.Empty;

    /// <summary>
    /// Rôle de l'utilisateur dans l'application
    /// MongoDB stocke l'enum comme string
    /// </summary>
    [BsonElement("role")]
    [BsonRepresentation(BsonType.String)]
    public UserRole Role { get; set; }

    /// <summary>
    /// URL de la photo de profil (optionnel)
    /// Peut pointer vers un service de stockage (AWS S3, Azure Blob, etc.)
    /// </summary>
    [BsonElement("profileImageUrl")]
    public string? ProfileImageUrl { get; set; }

    /// <summary>
    /// Numéro de téléphone (optionnel)
    /// </summary>
    [BsonElement("phoneNumber")]
    public string? PhoneNumber { get; set; }


    /// <summary>
    /// Liste des IDs d'associations UserAgency
    /// Permet de récupérer rapidement toutes les agences d'un utilisateur
    /// [BsonIgnore] - pas stocké directement, calculé via UserAgency
    /// </summary>
    [BsonIgnore]
    public List<string> UserAgencyIds { get; set; } = new();

    /// <summary>
    /// Indique si le compte utilisateur est actif
    /// Permet de désactiver un compte sans le supprimer
    /// </summary>
    [BsonElement("isActive")]
    public bool IsActive { get; set; } = true;

    /// <summary>
    /// Date de création du compte
    /// MongoDB peut stocker les dates nativement
    /// </summary>
    [BsonElement("createdAt")]
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    /// <summary>
    /// Date de dernière connexion (optionnel)
    /// Utile pour les statistiques et la sécurité
    /// </summary>
    [BsonElement("lastLoginAt")]
    public DateTime? LastLoginAt { get; set; }

    /// <summary>
    /// Préférence de thème de l'utilisateur
    /// Synchronisé avec l'application Flutter
    /// </summary>
    [BsonElement("themeMode")]
    [BsonRepresentation(BsonType.String)]
    public ThemeMode ThemeMode { get; set; } = ThemeMode.System;

    /// <summary>
    /// Token de rafraîchissement pour JWT (optionnel)
    /// Permet de renouveler le token d'accès sans redemander le mot de passe
    /// </summary>
    [BsonElement("refreshToken")]
    public string? RefreshToken { get; set; }

    /// <summary>
    /// Date d'expiration du refresh token
    /// </summary>
    [BsonElement("refreshTokenExpiresAt")]
    public DateTime? RefreshTokenExpiresAt { get; set; }

    /// <summary>
    /// Secret TOTP (Base32) pour récupération sans email
    /// </summary>
    [BsonElement("totpRecoverySecret")]
    public string? TotpRecoverySecret { get; set; }

    /// <summary>
    /// Indique si la récupération sécurisée sans email est activée
    /// </summary>
    [BsonElement("isRecoveryEnabled")]
    public bool IsRecoveryEnabled { get; set; } = false;

    /// <summary>
    /// Hashs BCrypt des codes de récupération à usage unique
    /// </summary>
    [BsonElement("recoveryCodeHashes")]
    public List<string> RecoveryCodeHashes { get; set; } = new();

    /// <summary>
    /// Date de configuration de la récupération
    /// </summary>
    [BsonElement("recoveryConfiguredAt")]
    public DateTime? RecoveryConfiguredAt { get; set; }

    /// <summary>
    /// Indique si le compte est marqué pour suppression (soft delete)
    /// Conforme au RGPD Article 17 (Droit à l'effacement)
    /// </summary>
    [BsonElement("isDeleted")]
    public bool IsDeleted { get; set; } = false;

    /// <summary>
    /// Date de la demande de suppression
    /// Utilisé pour calculer la période de rétractation (30 jours)
    /// </summary>
    [BsonElement("deletionRequestedAt")]
    public DateTime? DeletionRequestedAt { get; set; }

    /// <summary>
    /// Date prévue de la suppression définitive
    /// Après cette date, le compte ne peut plus être restauré
    /// </summary>
    [BsonElement("deletionScheduledFor")]
    public DateTime? DeletionScheduledFor { get; set; }

    /// <summary>
    /// Raison donnée pour la suppression du compte (optionnel)
    /// Utile pour les statistiques et l'amélioration du service
    /// </summary>
    [BsonElement("deletionReason")]
    public string? DeletionReason { get; set; }

    // Propriétés calculées (non stockées en base)

    /// <summary>
    /// Comment on peut restaurer le compte ?
    /// True si le compte peut encore être restauré (avant 30 jours)
    /// </summary>
    [BsonIgnore]
    public bool CanBeRestored => IsDeleted && DeletionScheduledFor.HasValue && DateTime.UtcNow < DeletionScheduledFor;

    /// <summary>
    /// Nombre de jours restants avant suppression définitive
    /// </summary>
    [BsonIgnore]
    public int DaysUntilDeletion => IsDeleted && DeletionScheduledFor.HasValue
        ? Math.Max(0, (int)(DeletionScheduledFor.Value - DateTime.UtcNow).TotalDays)
        : 0;

    // Propriétés calculées (non stockées en base)

    /// <summary>
    /// Nom complet de l'utilisateur
    /// [BsonIgnore] = cette propriété n'est pas stockée dans MongoDB
    /// Elle est calculée à partir de FirstName et LastName
    /// </summary>
    [BsonIgnore]
    public string FullName => $"{FirstName} {LastName}";

    /// <summary>
    /// Nom d'affichage du rôle en français
    /// Propriété calculée pour l'affichage dans l'interface
    /// </summary>
    [BsonIgnore]
    public string RoleDisplayName => Role switch
    {
        UserRole.SuperAdmin => "Super Administrateur",
        UserRole.Administrator => "Administrateur",
        UserRole.Commercial => "Commercial",
        UserRole.Secretary => "Secrétaire",
        _ => "Inconnu"
    };
}