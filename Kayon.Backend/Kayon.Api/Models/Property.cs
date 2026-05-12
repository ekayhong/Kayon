// Modèle Property pour MongoDB
// Représente une propriété immobilière avec toutes ses caractéristiques

using MongoDB.Bson;
using MongoDB.Bson.Serialization.Attributes;
using System.ComponentModel.DataAnnotations;

namespace Kayon.Api.Models;

/// <summary>
/// 📋 Type de bien immobilier
/// </summary>
public enum PropertyType
{
    Apartment,      // Appartement
    House,          // Maison
    Land,           // Terrain
    Commercial,     // Commerce
    Parking,        // Parking
    Building,       // Immeuble
    Office,         // Bureau
    Other           // Autre
}

/// <summary>
/// 💼 Type de transaction
/// </summary>
public enum TransactionType
{
    Sale,               // Full property sale
    Rental,             // Lease (residential/commercial)
    
    // Demembrement types (French market)
    LifeAnnuity,        // Viager (lump sum + lifetime annuity)
    BareOwnership,      // Nue-propriété sale (usufruct reserved)
    UsufructSale        // Vente d'usufruit seul
}

public enum UsufructType
{
    Life,       // Usufruit viager
    FixedTerm   // Usufruit temporaire (X ans)
}

public enum LifeAnnuityType
{
    Occupied,
    Free,
    TermSale
}

public enum IndexationPeriodicity
{
    Monthly,
    Quarterly,
    Yearly
}

public enum OccupantChargesResponsibility
{
    Seller,
    Buyer,
    Shared
}

public enum DemembrementType
{
    TemporaryBareOwnership,
    LifeLinked,
    FullOwnership
}

public enum UsufructRightType
{
    Usufruct,
    RightOfUseAndHabitation
}

public class DemembrementDetails
{
    [BsonElement("usufructType")]
    public UsufructType UsufructType { get; set; }

    [BsonElement("useAutomaticBareme")]
    public bool UseAutomaticBareme { get; set; } = true;

    // Données brutes saisies
    [BsonElement("usufructHolderBirthDate")]
    public DateTime? UsufructHolderBirthDate { get; set; }

    [BsonElement("usufructEndDate")]
    public DateTime? UsufructEndDate { get; set; } // pour l'usufruit a terme

    [BsonElement("usufructPercentage")]
    [Range(0, 100)]
    public decimal? UsufructPercentage { get; set; } // si tu veux saisir a la main

    [BsonElement("bareOwnershipPercentage")]
    [Range(0, 100)]
    public decimal? BareOwnershipPercentage { get; set; }

    // Valorisation
    [BsonElement("fullOwnershipValue")]
    [Range(0, double.MaxValue)]
    public decimal? FullOwnershipValue { get; set; } // base de calcul (souvent = NetSellerPrice)

    [BsonElement("usufructValue")]
    [Range(0, double.MaxValue)]
    public decimal? UsufructValue { get; set; }

    [BsonElement("bareOwnershipValue")]
    [Range(0, double.MaxValue)]
    public decimal? BareOwnershipValue { get; set; }

    // Viager spécifique
    [BsonElement("bouquetAmount")]
    [Range(0, double.MaxValue)]
    public decimal? BouquetAmount { get; set; }

    [BsonElement("monthlyAnnuity")]
    [Range(0, double.MaxValue)]
    public decimal? MonthlyAnnuity { get; set; }

    [BsonElement("annuityIndexationRule")]
    public string? AnnuityIndexationRule { get; set; } // texte libre ou code

    // Viager specifique
    [BsonElement("numberOfHeads")]
    [Range(1, 2)]
    public int? NumberOfHeads { get; set; }

    [BsonElement("head1BirthDate")]
    public DateTime? Head1BirthDate { get; set; }

    [BsonElement("head2BirthDate")]
    public DateTime? Head2BirthDate { get; set; }

    [BsonElement("lifeAnnuityType")]
    public LifeAnnuityType? LifeAnnuityType { get; set; }

    [BsonElement("isAnnuityIndexed")]
    public bool IsAnnuityIndexed { get; set; }

    [BsonElement("annuityIndexReference")]
    public string? AnnuityIndexReference { get; set; }

    [BsonElement("annuityIndexPeriodicity")]
    public IndexationPeriodicity? AnnuityIndexPeriodicity { get; set; }

    [BsonElement("isAnnuityReversible")]
    public bool IsAnnuityReversible { get; set; }

    [BsonElement("reversibilityRate")]
    [Range(0, 100)]
    public decimal? ReversibilityRate { get; set; }

    [BsonElement("occupantChargesResponsibility")]
    public OccupantChargesResponsibility? OccupantChargesResponsibility { get; set; }

    [BsonElement("estimatedLifeExpectancyYears")]
    [Range(0, double.MaxValue)]
    public decimal? EstimatedLifeExpectancyYears { get; set; }

    [BsonElement("referenceAge")]
    [Range(0, 130)]
    public int? ReferenceAge { get; set; }

    // Nue-propriete specifique
    [BsonElement("demembrementType")]
    public DemembrementType? DemembrementType { get; set; }

    [BsonElement("usufructDurationYears")]
    [Range(0, 130)]
    public int? UsufructDurationYears { get; set; }

    [BsonElement("plannedUsufructEndDate")]
    public DateTime? PlannedUsufructEndDate { get; set; }

    [BsonElement("usufructBeneficiaryContactId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? UsufructBeneficiaryContactId { get; set; }

    [BsonElement("bareOwnershipBeneficiaryContactId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? BareOwnershipBeneficiaryContactId { get; set; }

    [BsonElement("usufructShare")]
    [Range(0, 100)]
    public decimal? UsufructShare { get; set; }

    [BsonElement("bareOwnershipShare")]
    [Range(0, 100)]
    public decimal? BareOwnershipShare { get; set; }

    // Usufruit pur specifique
    [BsonElement("usufructRightType")]
    public UsufructRightType? UsufructRightType { get; set; }

    [BsonElement("canRentProperty")]
    public bool? CanRentProperty { get; set; }
}

/// <summary>
/// 🏷️ Statut du bien
/// </summary>
public enum PropertyStatus
{
    Available,      // Disponible
    UnderOffer,     // Sous offre
    Sold,           // Vendu
    Rented,         // Loué
    Archived,       // Archivé
    Withdrawn       // Retiré
}

/// <summary>
/// 🔥 Type de chauffage
/// </summary>
public enum HeatingType
{
    Gas,            // Gaz
    Electric,       // Électrique
    Wood,           // Bois
    Oil,            // Fioul
    HeatPump,       // Pompe à chaleur
    Other           // Autre
}

/// <summary>
/// 🍳 Type de cuisine
/// </summary>
public enum KitchenType
{
    Open,           // Ouverte
    Closed,         // Fermée
    American,       // Américaine
    Equipped,       // Équipée
    Other           // Autre
}

/// <summary>
/// 💧 Type d'eau chaude
/// </summary>
public enum HotWaterType
{
    Individual,     // Individuelle
    Collective,     // Collective
    Electric,       // Électrique
    Gas,            // Gaz
    Solar,          // Solaire
    Other           // Autre
}

/// <summary>
/// 🏠 Type de location
/// </summary>
public enum RentalType
{
    Unfurnished,    // Vide/Non meublé
    Furnished,      // Meublé
    Seasonal,       // Saisonnier
    Commercial,     // Commercial
    Professional,   // Professionnel
    StudentHousing, // Logement étudiant
    Other           // Autre
}

/// <summary>
/// 🌡️ Classe énergétique (DPE)
/// </summary>
public enum EnergyClass
{
    A, B, C, D, E, F, G
}

/// <summary>
/// Modèle Property - Représente une propriété immobilière
/// Collection: "properties"
/// </summary>
[BsonIgnoreExtraElements]
public class Property
{
    // Partie Publique
    [BsonId]
    [BsonRepresentation(BsonType.ObjectId)]
    public string Id { get; set; } = string.Empty;

    // 📋 Type de bien immobilier
    [BsonElement("propertyType")]
    public PropertyType PropertyType { get; set; }

    // 💼 Type de transaction
    [BsonElement("transactionType")]
    public TransactionType TransactionType { get; set; }

    [BsonElement("demembrement")]
    public DemembrementDetails? Demembrement { get; set; }

    // 🏷️ Statut du bien
    [BsonElement("status")]
    public PropertyStatus Status { get; set; } = PropertyStatus.Available;

    // 📝 Informations générales
    [BsonElement("title")]
    public string Title { get; set; } = string.Empty;

    [BsonElement("description")]
    public string? Description { get; set; }

    // 💰 Informations financières (en €)
    [BsonElement("netSellerPrice")]
    [Range(0, double.MaxValue)]
    public decimal? NetSellerPrice { get; set; }

    [BsonElement("agencyFeesIncludedPrice")]
    [Range(0, double.MaxValue)]
    public decimal? AgencyFeesIncludedPrice { get; set; }

    [BsonElement("monthlyRent")]
    [Range(0, double.MaxValue)]
    public decimal? MonthlyRent { get; set; }

    [BsonElement("monthlyCharges")]
    [Range(0, double.MaxValue)]
    public decimal? MonthlyCharges { get; set; }

    [BsonElement("propertyTax")]
    [Range(0, double.MaxValue)]
    public decimal? PropertyTax { get; set; }

    [BsonElement("housingTax")]
    [Range(0, double.MaxValue)]
    public decimal? HousingTax { get; set; }

    [BsonElement("agencyCommission")]
    [Range(0, double.MaxValue)]
    public decimal? AgencyCommission { get; set; }

    // 🏠 LOCATION : Informations spécifiques locations
    [BsonElement("securityDeposit")]
    [Range(0, double.MaxValue)]
    public decimal? SecurityDeposit { get; set; } // Dépôt de garantie / Caution

    [BsonElement("rentalAgencyFees")]
    [Range(0, double.MaxValue)]
    public decimal? RentalAgencyFees { get; set; } // Frais d'agence pour location

    [BsonElement("minRent")]
    [Range(0, double.MaxValue)]
    public decimal? MinRent { get; set; } // Loyer minimum (location saisonnière)

    [BsonElement("maxRent")]
    [Range(0, double.MaxValue)]
    public decimal? MaxRent { get; set; } // Loyer maximum (location saisonnière)

    [BsonElement("rentalType")]
    public RentalType? RentalType { get; set; } // Type de location (meublé, vide, saisonnier)

    [BsonElement("rentalDuration")]
    [Range(0, int.MaxValue)]
    public int? RentalDuration { get; set; } // Durée de location (en mois)

    [BsonElement("zoneTendue")]
    public bool ZoneTendue { get; set; } // Zone tendue pour l'encadrement des loyers et honoraires

    [BsonElement("interdictionLouer")]
    public bool InterdictionLouer { get; set; } // Interdiction de louer (passoire énergétique)

    [BsonElement("chargeDetails")]
    public string? ChargeDetails { get; set; } // Détail des charges (inclus/exclus)

    [BsonElement("hotWaterType")]
    public HotWaterType? HotWaterType { get; set; } // Type d'eau chaude

    [BsonElement("beddingsCount")]
    [Range(0, int.MaxValue)]
    public int? BeddingsCount { get; set; } // Nombre de couchages (location saisonnière)

    [BsonElement("minOccupants")]
    [Range(0, int.MaxValue)]
    public int? MinOccupants { get; set; } // Nombre minimum d'occupants

    [BsonElement("maxOccupants")]
    [Range(0, int.MaxValue)]
    public int? MaxOccupants { get; set; } // Nombre maximum d'occupants

    // 💰 LOCATION : Honoraires et informations administratives
    // Honoraires locataire
    [BsonElement("tenantPercentageRent")]
    [Range(0, 100)]
    public decimal? TenantPercentageRent { get; set; } // Pourcentage du loyer HC (locataire)

    [BsonElement("tenantSelectionFees")]
    [Range(0, double.MaxValue)]
    public decimal? TenantSelectionFees { get; set; } // Frais sélection locataire / Visites

    [BsonElement("leaseWritingFees")]
    [Range(0, double.MaxValue)]
    public decimal? LeaseWritingFees { get; set; } // Frais rédaction du bail

    [BsonElement("fileFees")]
    [Range(0, double.MaxValue)]
    public decimal? FileFees { get; set; } // Frais constitution dossier

    [BsonElement("inventoryFees")]
    [Range(0, double.MaxValue)]
    public decimal? InventoryFees { get; set; } // Frais état des lieux

    [BsonElement("otherAgencyFees")]
    [Range(0, double.MaxValue)]
    public decimal? OtherAgencyFees { get; set; } // Autres frais / Agence 2

    [BsonElement("autoCalculateTenantFees")]
    public bool AutoCalculateTenantFees { get; set; } // Calcul automatique honoraires locataire

    [BsonElement("percentageBasedCalculation")]
    public bool PercentageBasedCalculation { get; set; } // Mode calcul pourcentage (sinon forfaitaire)

    // Honoraires bailleur
    [BsonElement("landlordPercentageRent")]
    [Range(0, 100)]
    public decimal? LandlordPercentageRent { get; set; } // Pourcentage du loyer HC (bailleur)

    [BsonElement("landlordSelectionFees")]
    [Range(0, double.MaxValue)]
    public decimal? LandlordSelectionFees { get; set; } // Frais sélection locataire bailleur

    [BsonElement("landlordLeaseWritingFees")]
    [Range(0, double.MaxValue)]
    public decimal? LandlordLeaseWritingFees { get; set; } // Frais rédaction bail bailleur

    [BsonElement("landlordFileFees")]
    [Range(0, double.MaxValue)]
    public decimal? LandlordFileFees { get; set; } // Frais constitution dossier bailleur

    [BsonElement("landlordInventoryFees")]
    [Range(0, double.MaxValue)]
    public decimal? LandlordInventoryFees { get; set; } // Frais état des lieux bailleur

    [BsonElement("landlordOtherAgencyFees")]
    [Range(0, double.MaxValue)]
    public decimal? LandlordOtherAgencyFees { get; set; } // Autres frais bailleur

    [BsonElement("landlordTotalFees")]
    [Range(0, double.MaxValue)]
    public decimal? LandlordTotalFees { get; set; } // Total honoraires TTC bailleur

    [BsonElement("autoCalculateLandlordFees")]
    public bool AutoCalculateLandlordFees { get; set; } // Calcul automatique honoraires bailleur

    [BsonElement("landlordPercentageBasedCalculation")]
    public bool LandlordPercentageBasedCalculation { get; set; } // Mode calcul pourcentage bailleur

    [BsonElement("propertyCode")]
    public string? PropertyCode { get; set; } // Code interne du bien (legacy field)

    // �📏 Caractéristiques techniques
    [BsonElement("livingArea")]
    [Range(0, double.MaxValue)]
    public double? LivingArea { get; set; }

    [BsonElement("landArea")]
    [Range(0, double.MaxValue)]
    public double? LandArea { get; set; }

    [BsonElement("roomsCount")]
    [Range(1, int.MaxValue)]
    public int? RoomsCount { get; set; }

    [BsonElement("bedroomsCount")]
    [Range(0, int.MaxValue)]
    public int? BedroomsCount { get; set; }

    [BsonElement("bathroomsCount")]
    [Range(0, int.MaxValue)]
    public int? BathroomsCount { get; set; }

    [BsonElement("showerRoomsCount")]
    [Range(0, int.MaxValue)]
    public int? ShowerRoomsCount { get; set; }

    [BsonElement("toiletsCount")]
    [Range(0, int.MaxValue)]
    public int? ToiletsCount { get; set; }

    [BsonElement("floor")]
    public int? Floor { get; set; }

    [BsonElement("buildingFloorsCount")]
    [Range(0, int.MaxValue)]
    public int? BuildingFloorsCount { get; set; } // Nombre total d'etages de l'immeuble

    [BsonElement("orientation")]
    public string? Orientation { get; set; }

    [BsonElement("constructionYear")]
    [Range(1800, 2100)]
    public int? ConstructionYear { get; set; }

    [BsonElement("constructionType")]
    public string? ConstructionType { get; set; } // Type de construction (pierre, brique, béton, etc.)

    [BsonElement("heatingType")]
    public HeatingType? HeatingType { get; set; }

    [BsonElement("kitchenType")]
    public KitchenType? KitchenType { get; set; }

    // 📐 Surfaces détaillées
    [BsonElement("livingRoomArea")]
    [Range(0, double.MaxValue)]
    public double? LivingRoomArea { get; set; } // Surface séjour

    [BsonElement("terraceArea")]
    [Range(0, double.MaxValue)]
    public double? TerraceArea { get; set; } // Surface terrasse

    [BsonElement("gardenArea")]
    [Range(0, double.MaxValue)]
    public double? GardenArea { get; set; } // Surface jardin/terrain

    [BsonElement("cadastralArea")]
    [Range(0, double.MaxValue)]
    public double? CadastralArea { get; set; } // Surface cadastrale

    [BsonElement("totalArea")]
    [Range(0, double.MaxValue)]
    public double? TotalArea { get; set; } // Surface totale calculée

    [BsonElement("totalFloorArea")]
    [Range(0, double.MaxValue)]
    public double? TotalFloorArea { get; set; } // Surface plancher

    [BsonElement("groundFootprintArea")]
    [Range(0, double.MaxValue)]
    public double? GroundFootprintArea { get; set; } // Emprise au sol

    [BsonElement("groundFootprint")]
    [Range(0, double.MaxValue)]
    public double? GroundFootprint { get; set; } // Emprise au sol (m2), remplace le COS

    [BsonElement("maxHeight")]
    [Range(0, double.MaxValue)]
    public double? MaxHeight { get; set; } // Hauteur maximale autorisee (m)

    [BsonElement("setbackDistance")]
    [Range(0, double.MaxValue)]
    public double? SetbackDistance { get; set; } // Recul minimal par rapport aux limites (m)

    [BsonElement("zoneAArea")]
    [Range(0, double.MaxValue)]
    public double? ZoneAArea { get; set; } // Surface zone A urbaine

    // 🏠 Détails
    [BsonElement("floorAlias")]
    public string? FloorAlias { get; set; } // Alias d'étage (texte alternatif)

    [BsonElement("view")]
    public string? View { get; set; } // Vue (mer, montagne, rue, etc.)

    [BsonElement("exposure")]
    public string? Exposure { get; set; } // Exposition (Nord, Sud, Est, Ouest)

    [BsonElement("generalCondition")]
    public string? GeneralCondition { get; set; } // État général du bien

    // 🏬 Vente commerce : activite autorisee, bail et periodicites
    [BsonElement("authorizedActivity")]
    public string? AuthorizedActivity { get; set; } // Activite commerciale autorisee

    [BsonElement("legalForm")]
    public string? LegalForm { get; set; } // Forme juridique

    [BsonElement("leaseType")]
    public string? LeaseType { get; set; } // Type de bail

    [BsonElement("chargePeriodicity")]
    public string? ChargePeriodicity { get; set; } // Periodicite des charges

    [BsonElement("rentPeriodicity")]
    public string? RentPeriodicity { get; set; } // Periodicite du loyer

    [BsonElement("paymentFrequency")]
    public string? PaymentFrequency { get; set; } // Frequence de paiement

    [BsonElement("propertyTaxChargedToTenant")]
    public bool? PropertyTaxChargedToTenant { get; set; } // Taxe fonciere a charge du preneur

    [BsonElement("balconiesCount")]
    [Range(0, int.MaxValue)]
    public int? BalconiesCount { get; set; } // Nombre de balcons

    [BsonElement("terraceCount")]
    [Range(0, int.MaxValue)]
    public int? TerraceCount { get; set; } // Nombre de terrasses

    [BsonElement("cellarsCount")]
    [Range(0, int.MaxValue)]
    public int? CellarsCount { get; set; } // Nombre de caves

    [BsonElement("parkingsCount")]
    [Range(0, int.MaxValue)]
    public int? ParkingsCount { get; set; } // Nombre de parkings

    [BsonElement("garagesCount")]
    [Range(0, int.MaxValue)]
    public int? GaragesCount { get; set; } // Nombre de garages

    // 🏢 Caractéristiques copropriété
    [BsonElement("isCoProperty")]
    public bool IsCoProperty { get; set; } // Est une copropriété

    [BsonElement("lotsCount")]
    [Range(0, int.MaxValue)]
    public int? LotsCount { get; set; } // Nombre de lots en copropriété

    [BsonElement("coproAnnualChargesQuota")]
    [Range(0, double.MaxValue)]
    public decimal? CoproAnnualChargesQuota { get; set; } // Quote-part annuelle des charges de copropriete

    [BsonElement("coproTotalLots")]
    [Range(0, int.MaxValue)]
    public int? CoproTotalLots { get; set; } // Nombre total de lots dans l'immeuble

    [BsonElement("ongoingProcedures")]
    public string? OngoingProcedures { get; set; } // Procedures judiciaires en cours dans la copropriete

    [BsonElement("nominationType")]
    public string? NominationType { get; set; } // Type de nomination (PPE, SCI, etc.)

    [BsonElement("hasBackupPlan")]
    public bool HasBackupPlan { get; set; } // Possède un plan de sauvegarde

    // ⚖️ Critères légaux et réglementaires
    [BsonElement("isCarrezLaw")]
    public bool IsCarrezLaw { get; set; } // Sujet à la Loi Carrez

    // 💼 Informations financières complémentaires
    [BsonElement("averageAnnualCharges")]
    [Range(0, double.MaxValue)]
    public decimal? AverageAnnualCharges { get; set; } // Charges moyennes par an

    // 📅 Dates importantes
    [BsonElement("availableDate")]
    public DateTime? AvailableDate { get; set; } // Date de disponibilité

    [BsonElement("reducedFeesDate")]
    public DateTime? ReducedFeesDate { get; set; } // Date jusqu'au frais réduits

    // 🌍 Localisation complémentaire
    [BsonElement("sector")]
    public string? Sector { get; set; } // Secteur géographique

    [BsonElement("publicTown")]
    public string? PublicTown { get; set; } // Commune/ville publique pour l'affichage

    [BsonElement("publicPostalCode")]
    public string? PublicPostalCode { get; set; } // Code postal public pour l'affichage

    [BsonElement("propertyNature")]
    public string? PropertyNature { get; set; } // Nature du bien (détail du type)

    // 🌡️ Informations énergétiques réglementaires
    [BsonElement("energyLabel")]
    public string EnergyLabel { get; set; } = string.Empty; // Etiquette energie DPE (A a G)

    [BsonElement("climateLabel")]
    public string ClimateLabel { get; set; } = string.Empty; // Etiquette climat GES (A a G)

    [BsonElement("energyCostMinMax")]
    [Range(0, double.MaxValue)]
    public decimal EnergyCostMinMax { get; set; } // Cout annuel estime de l'energie

    [BsonElement("energyReferenceYear")]
    [Range(1900, 2100)]
    public int EnergyReferenceYear { get; set; } // Annee de reference des prix de l'energie

    // 🌡️ Diagnostic énergétique
    [BsonElement("energyDiagnosis")]
    public EnergyDiagnosis? EnergyDiagnosis { get; set; }

    // 📍 Localisation
    [BsonElement("address")]
    public Address Address { get; set; } = new();

    // 🖼️ Médias
    [BsonElement("medias")]
    public List<Media> Medias { get; set; } = new();

    // 🚪 Liste des pieces
    [BsonElement("roomDetails")]
    public List<PropertyRoom> RoomDetails { get; set; } = new();

    [BsonIgnore]
    public int PotentialProspectsCount { get; set; }

    // Partie Privée

    // 👥 Relations
    [BsonElement("owner")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? Owner { get; set; }

    [BsonElement("ownerDisplayName")]
    [BsonIgnoreIfNull]
    public string? OwnerDisplayName { get; set; }

    [BsonElement("buyerContact")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? BuyerContact { get; set; }

    [BsonElement("negotiatorUserId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string NegotiatorUserId { get; set; } = string.Empty; // ID utilisateur du négociateur qui a saisi le bien

    // 🏢 Agence associée
    [BsonElement("agencyId")]
    [BsonRepresentation(BsonType.ObjectId)]
    public string? AgencyId { get; set; }

    // 📄 Informations mandat
    [BsonElement("mandateType")]
    public string? MandateType { get; set; } // Type de mandat

    [BsonElement("mandateNumber")]
    public string? MandateNumber { get; set; } // Numéro de mandat

    [BsonElement("mandateStartDate")]
    public DateTime? MandateStartDate { get; set; } // Date de début du mandat

    [BsonElement("mandateEndDate")]
    public DateTime? MandateEndDate { get; set; } // Date d'échéance du mandat

    // 👥 Intervenants privés
    [BsonElement("ownerContactId")]
    public string? OwnerContactId { get; set; } // ID du contact propriétaire

    [BsonElement("notaryContactId")]
    public string? NotaryContactId { get; set; } // ID du contact notaire

    [BsonElement("syndicContactId")]
    public string? SyndicContactId { get; set; } // ID du contact syndic

    // 🏷️ Suivi commercial privé
    [BsonElement("salesOrigin")]
    public string? SalesOrigin { get; set; } // Origine de l'entrée du bien

    [BsonElement("saleReason")]
    public string? SaleReason { get; set; } // Raison de la vente

    [BsonElement("listedDate")]
    public DateTime? ListedDate { get; set; } // Date d'entrée du bien

    [BsonElement("soldDate")]
    public DateTime? SoldDate { get; set; } // Date de sortie/vente du bien

    // 🗂️ Données internes
    [BsonElement("keyNumber")]
    public string? KeyNumber { get; set; } // Numéro des clés

    [BsonElement("privateComment")]
    public string? PrivateComment { get; set; } // Commentaire privé / visite

    [BsonElement("landRegistryReference")]
    public string? LandRegistryReference { get; set; } // Référence cadastrale

    [BsonElement("lotNumber")]
    public string? LotNumber { get; set; } // Numéro de lot

    [BsonElement("internalCode")]
    public string? InternalCode { get; set; } // Code interne du bien

    [BsonElement("isSignboardDisplayed")]
    public bool IsSignboardDisplayed { get; set; } // Panneau affiché

    [BsonElement("isWindowDisplayEnabled")]
    public bool IsWindowDisplayEnabled { get; set; } // Affichage vitrine activé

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
}

/// <summary>
/// 🌡️ Diagnostic énergétique
/// </summary>
public class EnergyDiagnosis
{
    [BsonElement("energyClass")]
    public EnergyClass? EnergyClass { get; set; }

    [BsonElement("gesClass")]
    public EnergyClass? GesClass { get; set; }
}

/// <summary>
/// 🖼️ Média (photo, video)
/// </summary>
public class Media
{
    [BsonElement("id")]
    public string Id { get; set; } = string.Empty;

    [BsonElement("url")]
    public string Url { get; set; } = string.Empty;

    [BsonElement("type")]
    public MediaType Type { get; set; } = MediaType.Photo;

    [BsonElement("description")]
    public string? Description { get; set; }
}

/// <summary>
/// 🧱 Piece d'un bien
/// </summary>
public class PropertyRoom
{
    [BsonElement("name")]
    public string Name { get; set; } = string.Empty;

    [BsonElement("surface")]
    public double Surface { get; set; }

    [BsonElement("description")]
    public string? Description { get; set; }

    [BsonElement("features")]
    public Dictionary<string, object> Features { get; set; } = new();
}

/// <summary>
/// Type de média
/// </summary>
public enum MediaType
{
    Photo,
    Video
}
