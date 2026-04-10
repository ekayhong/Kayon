using MongoDB.Bson.Serialization.Attributes;
using System.ComponentModel.DataAnnotations;

namespace Kayon.Api.Models
{
    /// <summary>
    /// Adresse standardisée (Schema.org PostalAddress) pour Agency/User/Property [web:168]
    /// </summary>
    public class Address
    {
        [BsonElement("streetNumber")]
        public string? StreetNumber { get; set; }  // "12"

        [BsonElement("street")]
        public string? Street { get; set; }        // "Rue de la Paix"

        /// <summary> ou "route", "avenue" (Québec/France) </summary>
        [BsonElement("streetType")]
        public string? StreetType { get; set; }    // "Rue", "Avenue", "Boulevard"

        [BsonElement("postalCode")]
        [RegularExpression(@"^\d{5}$|^\d{5}-\d{4}$", ErrorMessage = "Invalid postal code")]
        public string? PostalCode { get; set; }

        [BsonElement("city")]
        public string? City { get; set; }

        [BsonElement("district")]
        public string? District { get; set; }      // Arrondissement, quartier (ex: "16ème", "Marais")

        [BsonElement("region")]
        public string? Region { get; set; }        // "Île-de-France", "Québec"

        [BsonElement("country")]
        public string? Country { get; set; }       // ISO "FR", "CA"

        [BsonElement("countryCode")]
        public string? CountryCode { get; set; }   // "FR", "CA" (ISO 3166-1 alpha-2)

        [BsonElement("coordinates")]
        public GeoCoordinates? Coordinates { get; set; }  // Optionnel géoloc
    }

    /// <summary> Géolocalisation simple </summary>
    public class GeoCoordinates
    {
        [BsonElement("lat")]
        public double Latitude { get; set; }

        [BsonElement("lng")]
        public double Longitude { get; set; }
    }
}
