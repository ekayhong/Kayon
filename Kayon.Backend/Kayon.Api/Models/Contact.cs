// Modèle Contact pour MongoDB
// Représente un contact (propriétaire, acheteur, locataire, etc.)

using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;
using System.ComponentModel.DataAnnotations;

namespace Kayon.Api.Models;

/// <summary>
/// 🎭 Type de contact
/// </summary>
public enum ContactType
{
    Owner,      // Propriétaire
    Buyer,      // Acheteur
    Tenant,     // Locataire
    Seller,     // Vendeur
    Investor,   // Investisseur
    Notary,     // Notaire
    PropertyManager // Syndic de copropriété
}

/// <summary>
/// Modèle Contact - Représente un contact client
/// Collection: "contacts"
/// </summary>
[BsonIgnoreExtraElements]
public class Contact
{
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string Id { get; set; } = string.Empty;

    [BsonElement("contactCode")]
    [BsonIgnoreIfNull]
    public string? ContactCode { get; set; }

    // 🎭 Rôles du contact (multiples possibles)
    [BsonElement("roles")]
    [BsonRepresentation(BsonType.String)]
    public List<ContactType> Roles { get; set; } = new();

    // 👤 Informations personnelles
    [BsonElement("title")]
    public Civility? Title { get; set; }

    [BsonElement("firstName")]
    public string? FirstName { get; set; }

    [BsonElement("lastName")]
    public string LastName { get; set; } = string.Empty;

    // 📊 Statut de la relation
    [BsonElement("relationStatus")]
    public string? RelationStatus { get; set; }

    // 📍 Source du contact
    [BsonElement("source")]
    public string? Source { get; set; }

    // 📞 Méthode de contact préférée
    [BsonElement("preferredContactMethod")]
    public string? PreferredContactMethod { get; set; }

    // 🌐 Langue et timezone
    [BsonElement("language")]
    public string? Language { get; set; }

    [BsonElement("timezone")]
    public string? Timezone { get; set; }

    // 🏷️ Tags
    [BsonElement("tags")]
    public List<string> Tags { get; set; } = new();

    // 🎯 Scores
    [BsonElement("trustScore")]
    public int? TrustScore { get; set; }

    [BsonElement("matchScore")]
    public double? MatchScore { get; set; }

    [BsonElement("heatScore")]
    public double? HeatScore { get; set; }

    // 📅 Dernière interaction
    [BsonElement("lastInteractionDate")]
    public DateTime? LastInteractionDate { get; set; }

    // 👤 Profils spécifiques
    [BsonElement("buyerProfile")]
    public BuyerProfile? BuyerProfile { get; set; }

    [BsonElement("tenantProfile")]
    public TenantProfile? TenantProfile { get; set; }

    [BsonElement("ownerProfile")]
    public OwnerProfile? OwnerProfile { get; set; }

    // 🔗 Liens
    [BsonElement("linkedPropertyIds")]
    public List<string> LinkedPropertyIds { get; set; } = new();

    [BsonElement("linkedDealIds")]
    public List<string> LinkedDealIds { get; set; } = new();

    // 📝 Interactions
    [BsonElement("interactions")]
    public List<ContactInteraction> Interactions { get; set; } = new();

    // 🏢 Agence associée
    [BsonElement("agencyId")]
    [BsonRepresentation(BsonType.ObjectId)]
    [BsonIgnoreIfNull]
    public string? AgencyId { get; set; }

    // 📧 Communications
    [BsonElement("email")]
    [BsonIgnoreIfNull]
    public string? Email { get; set; }

    [BsonElement("phoneNumbers")]
    public List<string> PhoneNumbers { get; set; } = new();

    // 🏠 Adresse
    [BsonElement("address")]
    public Address? Address { get; set; }

    // 🏠 Biens liés
    [BsonElement("ownedProperties")]
    public List<string> OwnedProperties { get; set; } = new();

    [BsonElement("interestedProperties")]
    public List<string> InterestedProperties { get; set; } = new();

    // 📝 Notes internes
    [BsonElement("notes")]
    public string? Notes { get; set; }

    // 🕐 Métadonnées audit
    [BsonElement("createdAt")]
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    [BsonElement("updatedAt")]
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    [BsonElement("createdBy")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string CreatedBy { get; set; } = string.Empty;

    [BsonElement("updatedBy")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? UpdatedBy { get; set; }

    // Propriété calculée
    [BsonIgnore]
    public string FullName => $"{FirstName} {LastName}".Trim();
}
