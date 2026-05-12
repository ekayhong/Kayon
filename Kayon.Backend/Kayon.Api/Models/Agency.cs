using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;
using System.Text.Json.Serialization;

namespace Kayon.Api.Models
{
    /// <summary>
    /// Représente une agence immobilière (entité adaptée pour MongoDB).
    /// </summary>
    public class Agency
    {
        /// <summary>
        /// MongoDB auto-generated ID
        /// </summary>
        [BsonId]
        [BsonRepresentation(BsonType.ObjectId)]
        public string? Id { get; set; }

        /// <summary>
        /// Code unique de l'agence (ex: K7XQ)
        /// Format: K + 3 caractères alphanumériques aléatoires
        /// Généré automatiquement à la création
        /// </summary>
        [BsonElement("code")]
        public string Code { get; set; } = string.Empty;

        /// <summary>
        /// SIREN equivalent (France-specific)
        /// </summary>
        [BsonElement("businessId")]
        public string? BusinessId { get; set; }

        /// <summary>
        /// SIRET equivalent (full 14-digit)
        /// </summary>
        [BsonElement("establishmentId")]
        public string? EstablishmentId { get; set; }

        /// <summary>
        /// Raison sociale
        /// </summary>
        [BsonElement("legalName")]
        public required string LegalName { get; set; }

        /// <summary>
        /// Forme juridique (ex: SARL, SAS, LLC) [web:1]
        /// </summary>
        [BsonElement("legalForm")]
        public string? LegalForm { get; set; }

        /// <summary>
        /// Code NAF/APE (activité principale)
        /// </summary>
        [BsonElement("nafApeCode")]
        public string? NafApeCode { get; set; }

        /// <summary>
        /// Date de création de l'entreprise
        /// </summary>
        [BsonElement("creationDate")]
        public DateTime? CreationDate { get; set; }

        /// <summary>
        /// Capital social en euros
        /// </summary>
        [BsonElement("shareCapital")]
        public decimal? ShareCapital { get; set; }

        /// <summary>
        /// Nombre d'employés
        /// </summary>
        [BsonElement("staffSize")]
        public int? StaffSize { get; set; }

        /// <summary>
        /// Nom du gérant
        /// </summary>
        [BsonElement("managerName")]
        public string? ManagerName { get; set; }

        /// <summary>
        /// Adresse complète (standardisée Schema.org PostalAddress)
        /// </summary>
        [BsonElement("address")]
        public Address? Address { get; set; }

        /// <summary>
        /// Téléphone principal
        /// </summary>
        [BsonElement("phone")]
        public string? Phone { get; set; }

        /// <summary>
        /// Email de contact
        /// </summary>
        [BsonElement("email")]
        public string? Email { get; set; }

        /// <summary>
        /// Site web
        /// </summary>
        [BsonElement("website")]
        public string? Website { get; set; }

        /// <summary>
        /// Carte professionnelle (obligatoire pour exercer)
        /// </summary>
        [BsonElement("professionalLicense")]
        public ProfessionalLicense? ProfessionalLicense { get; set; }

        /// <summary>
        /// Numéro de TVA intracommunautaire
        /// </summary>
        [BsonElement("vatIntraCommunity")]
        public string? VatIntraCommunity { get; set; }

        /// <summary>
        /// Zone géographique d'autorisation d'exercice
        /// </summary>
        [BsonElement("geographicArea")]
        public string? GeographicArea { get; set; }

        /// <summary>
        /// Couleur d'identification de l'agence (format hex: #RRGGBB)
        /// </summary>
        [BsonElement("brandColor")]
        public string BrandColor { get; set; } = GenerateRandomColor();

        /// <summary>
        /// URL du logo de l'agence
        /// </summary>
        [BsonElement("logoUrl")]
        public string? LogoUrl { get; set; }

        /// <summary>
        /// Indique si l'agence est active
        /// </summary>
        [BsonElement("isActive")]
        public bool IsActive { get; set; } = true;

        /// <summary>
        /// Date de création dans le système
        /// </summary>
        [BsonElement("createdAt")]
        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        // ...existing code...

        /// <summary>
        /// Prénom de l'administrateur (calculé depuis User)
        /// </summary>
        [BsonIgnore]
        [JsonPropertyName("adminFirstName")]
        public string? AdminFirstName { get; set; }
        
        /// <summary>
        /// Nom de l'administrateur (calculé depuis User)
        /// </summary>
        [BsonIgnore]
        [JsonPropertyName("adminLastName")]
        public string? AdminLastName { get; set; }

        /// <summary>
        /// Génère une couleur aléatoire en format hex
        /// </summary>
        private static string GenerateRandomColor()
        {
            var random = new Random();
            var r = random.Next(50, 230); // Éviter les couleurs trop sombres ou trop claires
            var g = random.Next(50, 230);
            var b = random.Next(50, 230);
            return $"#{r:X2}{g:X2}{b:X2}";
        }
    }


    /// <summary>
    /// Informations sur la carte professionnelle
    /// </summary>
    public class ProfessionalLicense
    {
        [BsonElement("licenseNumber")]
        public string? LicenseNumber { get; set; }

        [BsonElement("issuedBy")]
        public string? IssuedBy { get; set; }

        [BsonElement("issueDate")]
        public DateTime IssueDate { get; set; }

        [BsonElement("expiryDate")]
        public DateTime ExpiryDate { get; set; }
    }
}
