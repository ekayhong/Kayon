// DTOs (Data Transfer Objects) pour l'API
// Classes pour structurer les données échangées entre le client et l'API

namespace Kayon.Api.DTOs;

#region Authentication DTOs

/// <summary>
/// DTO pour la requête de connexion
/// Données envoyées par Flutter pour se connecter
/// </summary>
public class LoginRequestDto
{
    public string Email { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
    public string? AltchaPayload { get; set; }
}

public class BackOfficeLoginRequestDto
{
    public string Email { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
}

/// <summary>
/// DTO pour la réponse de connexion
/// Données renvoyées après une connexion réussie
/// </summary>
public class LoginResponseDto
{
    public string AccessToken { get; set; } = string.Empty;
    public string RefreshToken { get; set; } = string.Empty;
    public DateTime ExpiresAt { get; set; }
    public UserDto User { get; set; } = null!;
}

/// <summary>
/// DTO pour le rafraîchissement du token
/// </summary>
public class RefreshTokenRequestDto
{
    public string RefreshToken { get; set; } = string.Empty;
}

public class PasswordRecoverySetupResponseDto
{
    public string Secret { get; set; } = string.Empty;
    public string OtpauthUri { get; set; } = string.Empty;
    public List<string> RecoveryCodes { get; set; } = new();
}

public class ForgotPasswordStartRequestDto
{
    public string Email { get; set; } = string.Empty;
    public string RecoveryCode { get; set; } = string.Empty;
    public string? AltchaPayload { get; set; }
}

public class ForgotPasswordStartResponseDto
{
    public string ResetToken { get; set; } = string.Empty;
    public DateTime ExpiresAt { get; set; }
}

public class ForgotPasswordResetRequestDto
{
    public string ResetToken { get; set; } = string.Empty;
    public string NewPassword { get; set; } = string.Empty;
}

#endregion

#region User DTOs

/// <summary>
/// DTO pour l'affichage des informations utilisateur
/// Version "propre" sans données sensibles (pas de mot de passe)
/// </summary>
public class UserDto
{
    public string Id { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string FirstName { get; set; } = string.Empty;
    public string LastName { get; set; } = string.Empty;
    public string Role { get; set; } = string.Empty;
    public string? ProfileImageUrl { get; set; }
    public string? Phone { get; set; }
    public bool IsActive { get; set; }
    public DateTime CreatedAt { get; set; }
    public DateTime? LastLogin { get; set; }
    public string ThemeMode { get; set; } = string.Empty;
    
    // Propriétés calculées
    public string FullName { get; set; } = string.Empty;
    public string RoleDisplayName { get; set; } = string.Empty;
}

/// <summary>
/// DTO pour la création d'un utilisateur
/// </summary>
public class CreateUserRequestDto
{
    public string Email { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
    public string FirstName { get; set; } = string.Empty;
    public string LastName { get; set; } = string.Empty;
    public string Role { get; set; } = string.Empty;
    public string? Phone { get; set; }
}

/// <summary>
/// DTO pour la mise à jour d'un utilisateur
/// </summary>
public class UpdateUserRequestDto
{
    public string? Civility { get; set; }
    public string? FirstName { get; set; }
    public string? LastName { get; set; }
    public string? Email { get; set; }
    public string? PhoneNumber { get; set; }
    public string? Role { get; set; }
    public bool? IsActive { get; set; }
}

/// <summary>
/// DTO pour la mise à jour du profil utilisateur
/// </summary>
public class UpdateUserProfileDto
{
    public string FirstName { get; set; } = string.Empty;
    public string LastName { get; set; } = string.Empty;
    public string? Phone { get; set; }
    public string? ProfileImageUrl { get; set; }
    public string ThemeMode { get; set; } = string.Empty;
}

/// <summary>
/// DTO pour le changement de mot de passe
/// </summary>
public class ChangePasswordDto
{
    public string CurrentPassword { get; set; } = string.Empty;
    public string NewPassword { get; set; } = string.Empty;
}

#endregion

#region Property DTOs

/// <summary>
/// DTO pour l'affichage des propriétés
/// Version complète avec toutes les informations publiques et privées
/// </summary>
public class PropertyDto
{
    // 🆔 Identification
    public string Id { get; set; } = string.Empty;

    // 📋 Type et catégorie
    public string Type { get; set; } = string.Empty;
    public string TransactionType { get; set; } = string.Empty;
    public string Status { get; set; } = string.Empty;
    public DemembrementDetailsDto? Demembrement { get; set; }

    // 📝 Informations générales
    public string Title { get; set; } = string.Empty;
    public string? Description { get; set; }

    // 💰 Informations financières
    public decimal? NetSellerPrice { get; set; }
    public decimal? AgencyFeesIncludedPrice { get; set; }
    public decimal? MonthlyRent {get; set; }
    public decimal? MonthlyCharges { get; set; }
    public decimal? PropertyTax { get; set; }
    public decimal? HousingTax { get; set; }
    public decimal? AgencyCommission { get; set; }
    public decimal? AverageAnnualCharges { get; set; }

    // 🏠 Informations spécifiques locations
    public decimal? SecurityDeposit { get; set; }
    public decimal? RentalAgencyFees { get; set; }
    public decimal? MinRent { get; set; }
    public decimal? MaxRent { get; set; }
    public string? RentalType { get; set; }
    public int? RentalDuration { get; set; }
    public bool ZoneTendue { get; set; }
    public bool InterdictionLouer { get; set; }
    public string? ChargeDetails { get; set; }
    public string? HotWaterType { get; set; }
    public int? BeddingsCount { get; set; }
    public int? MinOccupants { get; set; }
    public int? MaxOccupants { get; set; }
    
    // 💰 Honoraires et informations administratives location
    public decimal? TenantPercentageRent { get; set; }
    public decimal? TenantSelectionFees { get; set; }
    public decimal? LeaseWritingFees { get; set; }
    public decimal? FileFees { get; set; }
    public decimal? InventoryFees { get; set; }
    public decimal? OtherAgencyFees { get; set; }
    public bool AutoCalculateTenantFees { get; set; }
    public bool PercentageBasedCalculation { get; set; }
    public decimal? LandlordPercentageRent { get; set; }
    public decimal? LandlordSelectionFees { get; set; }
    public decimal? LandlordLeaseWritingFees { get; set; }
    public decimal? LandlordFileFees { get; set; }
    public decimal? LandlordInventoryFees { get; set; }
    public decimal? LandlordOtherAgencyFees { get; set; }
    public decimal? LandlordTotalFees { get; set; }
    public bool AutoCalculateLandlordFees { get; set; }
    public bool LandlordPercentageBasedCalculation { get; set; }
    public string? PropertyCode { get; set; }

    // 📏 Caractéristiques techniques
    public double? LivingArea { get; set; }
    public double? LandArea { get; set; }
    public int? RoomsCount { get; set; }
    public int? BedroomsCount { get; set; }
    public int? BathroomsCount { get; set; }
    public int? ShowerRoomsCount { get; set; }
    public int? ToiletsCount { get; set; }
    public int? Floor { get; set; }
    public int? BuildingFloorsCount { get; set; }
    public string? Orientation { get; set; }
    public int? ConstructionYear { get; set; }
    public string? ConstructionType { get; set; }
    public string? HeatingType { get; set; }
    public string? KitchenType { get; set; }

    // 📐 Surfaces détaillées
    public double? LivingRoomArea { get; set; }
    public double? TerraceArea { get; set; }
    public double? GardenArea { get; set; }
    public double? CadastralArea { get; set; }
    public double? TotalArea { get; set; }
    public double? TotalFloorArea { get; set; }
    public double? GroundFootprintArea { get; set; }
    public double? GroundFootprint { get; set; }
    public double? MaxHeight { get; set; }
    public double? SetbackDistance { get; set; }
    public double? ZoneAArea { get; set; }

    // 🏠 Détails
    public string? FloorAlias { get; set; }
    public string? View { get; set; }
    public string? Exposure { get; set; }
    public string? GeneralCondition { get; set; }
    public string? AuthorizedActivity { get; set; } // Activité commerciale autorisée
    public string? LegalForm { get; set; }
    public string? LeaseType { get; set; }
    public string? ChargePeriodicity { get; set; }
    public string? RentPeriodicity { get; set; }
    public string? PaymentFrequency { get; set; }
    public bool? PropertyTaxChargedToTenant { get; set; }
    public int? BalconiesCount { get; set; }
    public int? TerraceCount { get; set; }
    public int? CellarsCount { get; set; }
    public int? ParkingsCount { get; set; }
    public int? GaragesCount { get; set; }

    // 🏢 Copropriété
    public bool IsCoProperty { get; set; }
    public int? LotsCount { get; set; }
    public decimal? CoproAnnualChargesQuota { get; set; }
    public int? CoproTotalLots { get; set; }
    public string? OngoingProcedures { get; set; }
    public string? NominationType { get; set; }
    public bool HasBackupPlan { get; set; }

    // ⚖️ Critères légaux
    public bool IsCarrezLaw { get; set; }

    // 📅 Dates importantes
    public DateTime? AvailableDate { get; set; }
    public DateTime? ReducedFeesDate { get; set; }

    // 🌍 Localisation
    public string? Sector { get; set; }
    public string? PublicTown { get; set; }
    public string? PublicPostalCode { get; set; }
    public string? PropertyNature { get; set; }

    // 🌡️ Informations énergétiques réglementaires
    public string EnergyLabel { get; set; } = string.Empty;
    public string ClimateLabel { get; set; } = string.Empty;
    public decimal EnergyCostMinMax { get; set; }
    public int EnergyReferenceYear { get; set; }

    // 📝 Détails spécifiques

    // 🌡️ Diagnostic énergétique
    public EnergyDiagnosisDto? EnergyDiagnosis { get; set; }

    // 📍 Adresse
    public AddressDto Address { get; set; } = new();

    // 🖼️ Médias
    public List<MediaDto> Medias { get; set; } = new();

    // 🚪 Pièces
    public List<RoomDto> RoomDetails { get; set; } = new();

    // Partie Privée (peut être vide selon les permissions)

    // 👥 Relations
    public string? Owner { get; set; }
    public string? BuyerContact { get; set; }
    public string Agent { get; set; } = string.Empty;
    public string? AgencyId { get; set; }

    // 📄 Informations mandat
    public string? MandateType { get; set; }
    public string? MandateNumber { get; set; }
    public DateTime? MandateStartDate { get; set; }
    public DateTime? MandateEndDate { get; set; }

    // 👥 Intervenants privés
    public string? OwnerContactId { get; set; }
    public string? NotaryContactId { get; set; }
    public string? SyndicContactId { get; set; }

    // 🏷️ Suivi commercial privé
    public string? SalesOrigin { get; set; }
    public string? SaleReason { get; set; }
    public DateTime? ListedDate { get; set; }
    public DateTime? SoldDate { get; set; }

    // 🗂️ Données internes
    public string? KeyNumber { get; set; }
    public string? PrivateComment { get; set; }
    public string? LandRegistryReference { get; set; }
    public string? LotNumber { get; set; }
    public string? InternalCode { get; set; }
    public bool IsSignboardDisplayed { get; set; }
    public bool IsWindowDisplayEnabled { get; set; }

    // 🧾 Viager privé

    // 🕐 Métadonnées audit
    public DateTime CreatedAt { get; set; }
    public DateTime UpdatedAt { get; set; }
}

/// <summary>
/// DTO pour la création/mise à jour d'une propriété
/// </summary>
public class CreateUpdatePropertyDto
{
    // 📋 Type et catégorie
    public string Type { get; set; } = string.Empty;
    public string TransactionType { get; set; } = string.Empty;
    public string Status { get; set; } = string.Empty;
    public CreateUpdateDemembrementDetailsDto? Demembrement { get; set; }

    // 📝 Informations générales
    public string Title { get; set; } = string.Empty;
    public string? Description { get; set; }

    // 💰 Informations financières
    public decimal? NetSellerPrice { get; set; }
    public decimal? AgencyFeesIncludedPrice { get; set; }
    public decimal? MonthlyRent { get; set; }
    public decimal? MonthlyCharges { get; set; }
    public decimal? PropertyTax { get; set; }
    public decimal? HousingTax { get; set; }
    public decimal? AgencyCommission { get; set; }
    public decimal? AverageAnnualCharges { get; set; }

    // 🏠 Informations spécifiques locations
    public decimal? SecurityDeposit { get; set; }
    public decimal? RentalAgencyFees { get; set; }
    public decimal? MinRent { get; set; }
    public decimal? MaxRent { get; set; }
    public string? RentalType { get; set; }
    public int? RentalDuration { get; set; }
    public bool ZoneTendue { get; set; }
    public bool InterdictionLouer { get; set; }
    public string? ChargeDetails { get; set; }
    public string? HotWaterType { get; set; }
    public int? BeddingsCount { get; set; }
    public int? MinOccupants { get; set; }
    public int? MaxOccupants { get; set; }
    
    // 💰 Honoraires et informations administratives location
    public decimal? TenantPercentageRent { get; set; }
    public decimal? TenantSelectionFees { get; set; }
    public decimal? LeaseWritingFees { get; set; }
    public decimal? FileFees { get; set; }
    public decimal? InventoryFees { get; set; }
    public decimal? OtherAgencyFees { get; set; }
    public bool AutoCalculateTenantFees { get; set; }
    public bool PercentageBasedCalculation { get; set; }
    public decimal? LandlordPercentageRent { get; set; }
    public decimal? LandlordSelectionFees { get; set; }
    public decimal? LandlordLeaseWritingFees { get; set; }
    public decimal? LandlordFileFees { get; set; }
    public decimal? LandlordInventoryFees { get; set; }
    public decimal? LandlordOtherAgencyFees { get; set; }
    public decimal? LandlordTotalFees { get; set; }
    public bool AutoCalculateLandlordFees { get; set; }
    public bool LandlordPercentageBasedCalculation { get; set; }

    // 📏 Caractéristiques techniques
    public double? LivingArea { get; set; }
    public double? LandArea { get; set; }
    public int? RoomsCount { get; set; }
    public int? BedroomsCount { get; set; }
    public int? BathroomsCount { get; set; }
    public int? ShowerRoomsCount { get; set; }
    public int? ToiletsCount { get; set; }
    public int? Floor { get; set; }
    public int? BuildingFloorsCount { get; set; }
    public string? Orientation { get; set; }
    public int? ConstructionYear { get; set; }
    public string? ConstructionType { get; set; }
    public string? HeatingType { get; set; }
    public string? KitchenType { get; set; }

    // 📐 Surfaces détaillées
    public double? LivingRoomArea { get; set; }
    public double? TerraceArea { get; set; }
    public double? GardenArea { get; set; }
    public double? CadastralArea { get; set; }
    public double? TotalArea { get; set; }
    public double? TotalFloorArea { get; set; }
    public double? GroundFootprintArea { get; set; }
    public double? GroundFootprint { get; set; }
    public double? MaxHeight { get; set; }
    public double? SetbackDistance { get; set; }
    public double? ZoneAArea { get; set; }

    // 🏠 Détails
    public string? FloorAlias { get; set; }
    public string? View { get; set; }
    public string? Exposure { get; set; }
    public string? GeneralCondition { get; set; }
    public string? AuthorizedActivity { get; set; }
    public string? LegalForm { get; set; }
    public string? LeaseType { get; set; }
    public string? ChargePeriodicity { get; set; }
    public string? RentPeriodicity { get; set; }
    public string? PaymentFrequency { get; set; }
    public bool? PropertyTaxChargedToTenant { get; set; }
    public int? BalconiesCount { get; set; }
    public int? TerraceCount { get; set; }
    public int? CellarsCount { get; set; }
    public int? ParkingsCount { get; set; }
    public int? GaragesCount { get; set; }

    // 🏢 Copropriété
    public bool IsCoProperty { get; set; }
    public int? LotsCount { get; set; }
    public decimal? CoproAnnualChargesQuota { get; set; }
    public int? CoproTotalLots { get; set; }
    public string? OngoingProcedures { get; set; }
    public string? NominationType { get; set; }
    public bool HasBackupPlan { get; set; }

    // ⚖️ Critères légaux
    public bool IsCarrezLaw { get; set; }

    // 📅 Dates importantes
    public DateTime? AvailableDate { get; set; }
    public DateTime? ReducedFeesDate { get; set; }

    // 🌍 Localisation
    public string? Sector { get; set; }
    public string? PublicTown { get; set; }
    public string? PublicPostalCode { get; set; }
    public string? PropertyNature { get; set; }

    // 🌡️ Informations énergétiques réglementaires
    public string EnergyLabel { get; set; } = string.Empty;
    public string ClimateLabel { get; set; } = string.Empty;
    public decimal EnergyCostMinMax { get; set; }
    public int EnergyReferenceYear { get; set; }

    // 📝 Détails spécifiques

    // 🌡️ Diagnostic énergétique
    public CreateUpdateEnergyDiagnosisDto? EnergyDiagnosis { get; set; }

    // 📍 Adresse
    public CreateUpdateAddressDto Address { get; set; } = new();

    // 🖼️ Médias
    public List<CreateUpdateMediaDto> Medias { get; set; } = new();

    // 🚪 Pièces
    public List<CreateUpdateRoomDto> RoomDetails { get; set; } = new();

    // Partie Privée (optionnel selon les permissions)

    // 👥 Relations
    public string? Owner { get; set; }
    public string? BuyerContact { get; set; }
    public string? Agent { get; set; }
    public string? AgencyId { get; set; }

    // 📄 Informations mandat
    public string? MandateType { get; set; }
    public string? MandateNumber { get; set; }
    public DateTime? MandateStartDate { get; set; }
    public DateTime? MandateEndDate { get; set; }

    // 👥 Intervenants privés
    public string? OwnerContactId { get; set; }
    public string? NotaryContactId { get; set; }
    public string? SyndicContactId { get; set; }

    // 🏷️ Suivi commercial privé
    public string? SalesOrigin { get; set; }
    public string? SaleReason { get; set; }
    public DateTime? ListedDate { get; set; }
    public DateTime? SoldDate { get; set; }

    // 🗂️ Données internes
    public string? KeyNumber { get; set; }
    public string? PrivateComment { get; set; }
    public string? LandRegistryReference { get; set; }
    public string? LotNumber { get; set; }
    public string? InternalCode { get; set; }
    public bool IsSignboardDisplayed { get; set; }
    public bool IsWindowDisplayEnabled { get; set; }

    // 🧾 Viager privé
}

public class DemembrementDetailsDto
{
    public string UsufructType { get; set; } = string.Empty;
    public bool UseAutomaticBareme { get; set; }
    public DateTime? UsufructHolderBirthDate { get; set; }
    public DateTime? UsufructEndDate { get; set; }
    public decimal? UsufructPercentage { get; set; }
    public decimal? BareOwnershipPercentage { get; set; }
    public decimal? FullOwnershipValue { get; set; }
    public decimal? UsufructValue { get; set; }
    public decimal? BareOwnershipValue { get; set; }
    public decimal? BouquetAmount { get; set; }
    public decimal? MonthlyAnnuity { get; set; }
    public string? AnnuityIndexationRule { get; set; }

    // Viager specifique
    public int? NumberOfHeads { get; set; }
    public DateTime? Head1BirthDate { get; set; }
    public DateTime? Head2BirthDate { get; set; }
    public string? LifeAnnuityType { get; set; }
    public bool IsAnnuityIndexed { get; set; }
    public string? AnnuityIndexReference { get; set; }
    public string? AnnuityIndexPeriodicity { get; set; }
    public bool IsAnnuityReversible { get; set; }
    public decimal? ReversibilityRate { get; set; }
    public string? OccupantChargesResponsibility { get; set; }
    public decimal? EstimatedLifeExpectancyYears { get; set; }
    public int? ReferenceAge { get; set; }

    // Nue-propriete specifique
    public string? DemembrementType { get; set; }
    public int? UsufructDurationYears { get; set; }
    public DateTime? PlannedUsufructEndDate { get; set; }
    public string? UsufructBeneficiaryContactId { get; set; }
    public string? BareOwnershipBeneficiaryContactId { get; set; }
    public decimal? UsufructShare { get; set; }
    public decimal? BareOwnershipShare { get; set; }

    // Usufruit pur specifique
    public string? UsufructRightType { get; set; }
    public bool? CanRentProperty { get; set; }
}

public class CreateUpdateDemembrementDetailsDto
{
    public string UsufructType { get; set; } = string.Empty;
    public bool UseAutomaticBareme { get; set; } = true;
    public DateTime? UsufructHolderBirthDate { get; set; }
    public DateTime? UsufructEndDate { get; set; }
    public decimal? UsufructPercentage { get; set; }
    public decimal? BareOwnershipPercentage { get; set; }
    public decimal? FullOwnershipValue { get; set; }
    public decimal? UsufructValue { get; set; }
    public decimal? BareOwnershipValue { get; set; }
    public decimal? BouquetAmount { get; set; }
    public decimal? MonthlyAnnuity { get; set; }
    public string? AnnuityIndexationRule { get; set; }

    // Viager specifique
    public int? NumberOfHeads { get; set; }
    public DateTime? Head1BirthDate { get; set; }
    public DateTime? Head2BirthDate { get; set; }
    public string? LifeAnnuityType { get; set; }
    public bool IsAnnuityIndexed { get; set; }
    public string? AnnuityIndexReference { get; set; }
    public string? AnnuityIndexPeriodicity { get; set; }
    public bool IsAnnuityReversible { get; set; }
    public decimal? ReversibilityRate { get; set; }
    public string? OccupantChargesResponsibility { get; set; }
    public decimal? EstimatedLifeExpectancyYears { get; set; }
    public int? ReferenceAge { get; set; }

    // Nue-propriete specifique
    public string? DemembrementType { get; set; }
    public int? UsufructDurationYears { get; set; }
    public DateTime? PlannedUsufructEndDate { get; set; }
    public string? UsufructBeneficiaryContactId { get; set; }
    public string? BareOwnershipBeneficiaryContactId { get; set; }
    public decimal? UsufructShare { get; set; }
    public decimal? BareOwnershipShare { get; set; }

    // Usufruit pur specifique
    public string? UsufructRightType { get; set; }
    public bool? CanRentProperty { get; set; }
}

/// <summary>
/// DTO pour les pièces d'une propriété
/// </summary>
public class RoomDto
{
    public string Name { get; set; } = string.Empty;
    public double Surface { get; set; }
    public string? Description { get; set; }
    public Dictionary<string, object> Features { get; set; } = new();
}

/// <summary>
/// DTO pour la création/mise à jour d'une pièce
/// </summary>
public class CreateUpdateRoomDto
{
    public string Name { get; set; } = string.Empty;
    public double Surface { get; set; }
    public string? Description { get; set; }
    public Dictionary<string, object> Features { get; set; } = new();
}

/// <summary>
/// DTO pour un media (photo)
/// </summary>
public class MediaDto
{
    public string Id { get; set; } = string.Empty;
    public string Url { get; set; } = string.Empty;
    public string Type { get; set; } = string.Empty;
    public string? Description { get; set; }
    public int Order { get; set; }
}

/// <summary>
/// DTO pour la création/mise à jour d'un média
/// </summary>
public class CreateUpdateMediaDto
{
    public string Url { get; set; } = string.Empty;
    public string Type { get; set; } = string.Empty;
    public string? Description { get; set; }
    public int Order { get; set; }
}

/// <summary>
/// DTO pour le diagnostic énergétique
/// </summary>
public class EnergyDiagnosisDto
{
    public string? EnergyClass { get; set; }
    public string? GesClass { get; set; }
}

/// <summary>
/// DTO pour la création/mise à jour d'un diagnostic énergétique
/// </summary>
public class CreateUpdateEnergyDiagnosisDto
{
    public string? EnergyClass { get; set; }
    public string? GesClass { get; set; }
}

/// <summary>
/// DTO pour l'adresse
/// </summary>
public class AddressDto
{
    public string? StreetNumber { get; set; }
    public string? Street { get; set; }
    public string? StreetType { get; set; }
    public string? PostalCode { get; set; }
    public string? City { get; set; }
    public string? District { get; set; }
    public string? Region { get; set; }
    public string? Country { get; set; }
    public string? CountryCode { get; set; }
    public double[]? Coordinates { get; set; }
}

/// <summary>
/// DTO pour la création/mise à jour d'une adresse
/// </summary>
public class CreateUpdateAddressDto
{
    public string? StreetNumber { get; set; }
    public string? Street { get; set; }
    public string? StreetType { get; set; }
    public string? PostalCode { get; set; }
    public string? City { get; set; }
    public string? District { get; set; }
    public string? Region { get; set; }
    public string? Country { get; set; }
    public string? CountryCode { get; set; }
    public double[]? Coordinates { get; set; }
}

/// <summary>
/// DTO pour reordonner les medias d'un bien
/// </summary>
public class ReorderMediaRequest
{
    public string PropertyId { get; set; } = string.Empty;
    public List<string> MediaIds { get; set; } = new();
}

/// <summary>
/// DTO pour mettre à jour la description d'un média
/// </summary>
public class UpdateMediaDescriptionRequest
{
    public string? Description { get; set; }
}

#endregion

#region Search and Filter DTOs

/// <summary>
/// DTO pour les critères de recherche de propriétés
/// Correspond aux filtres disponibles dans l'app Flutter
/// </summary>
public class PropertySearchDto
{
    public string? Type { get; set; }
    public string? Category { get; set; }
    public string? Status { get; set; }
    public string? CommercialId { get; set; }
    public decimal? MinPrice { get; set; }
    public decimal? MaxPrice { get; set; }
    public double? MinSurface { get; set; }
    public double? MaxSurface { get; set; }
    public int? MinRooms { get; set; }
    public string? City { get; set; }
    public string? SearchText { get; set; }
    
    // Pagination
    public int Page { get; set; } = 1;
    public int PageSize { get; set; } = 20;
    
    // Tri
    public string? SortBy { get; set; }
    public bool SortDescending { get; set; } = false;
}

/// <summary>
/// DTO pour les résultats paginés
/// </summary>
/// <typeparam name="T">Type des éléments</typeparam>
public class PagedResultDto<T>
{
    public List<T> Items { get; set; } = new();
    public int TotalCount { get; set; }
    public int Page { get; set; }
    public int PageSize { get; set; }
    public int TotalPages { get; set; }
    public bool HasNextPage { get; set; }
    public bool HasPreviousPage { get; set; }
}

#endregion

#region Response DTOs

/// <summary>
/// DTO générique pour les réponses API
/// Standardise le format des réponses
/// </summary>
/// <typeparam name="T">Type des données</typeparam>
public class ApiResponseDto<T>
{
    public bool Success { get; set; }
    public string Message { get; set; } = string.Empty;
    public T? Data { get; set; }
    public List<string> Errors { get; set; } = new();
}

/// <summary>
/// DTO pour les statistiques du dashboard
/// </summary>
public class DashboardStatsDto
{
    public int TotalProperties { get; set; }
    public int AvailableProperties { get; set; }
    public int SoldProperties { get; set; }
    public int RentedProperties { get; set; }
    public int TotalContacts { get; set; }
    public Dictionary<string, int> PropertiesByType { get; set; } = new();
    public Dictionary<string, int> PropertiesByStatus { get; set; } = new();
}

#endregion

#region RGPD & Privacy DTOs

/// <summary>
/// DTO pour l'exportation des données personnelles
/// Article 15 RGPD - Droit d'accès aux données
/// Contient toutes les données de l'utilisateur en format structuré
/// </summary>
public class UserDataExportDto
{
    /// <summary>
    /// Métadonnées de l'export
    /// </summary>
    public class ExportMetadata
    {
        public DateTime ExportedAt { get; set; } = DateTime.UtcNow;
        public string ExportedBy { get; set; } = "User";
        public string Version { get; set; } = "1.0";
        public string DataProtectionBasis { get; set; } = "RGPD Article 15 (Right to Access)";
    }

    public ExportMetadata Metadata { get; set; } = new();

    /// <summary>
    /// Données de l'utilisateur
    /// </summary>
    public class UserPersonalData
    {
        public string Id { get; set; } = string.Empty;
        public string Email { get; set; } = string.Empty;
        public string FirstName { get; set; } = string.Empty;
        public string LastName { get; set; } = string.Empty;
        public string Civility { get; set; } = string.Empty;
        public string PhoneNumber { get; set; } = string.Empty;
        public string Role { get; set; } = string.Empty;
        public string ThemeMode { get; set; } = string.Empty;
        public string ProfileImageUrl { get; set; } = string.Empty;
        public bool IsActive { get; set; }
        public DateTime CreatedAt { get; set; }
        public DateTime? LastLoginAt { get; set; }
    }

    public UserPersonalData User { get; set; } = new();

    /// <summary>
    /// Liste des propriétés associées à l'utilisateur
    /// </summary>
    public List<object> Properties { get; set; } = new();

    /// <summary>
    /// Liste des contacts créés/modifiés par l'utilisateur
    /// </summary>
    public List<object> Contacts { get; set; } = new();

    /// <summary>
    /// Historique des accès et activité
    /// </summary>
    public class ActivityLog
    {
        public DateTime? LastLoginAt { get; set; }
        public DateTime CreatedAt { get; set; }
        public int PropertyCount { get; set; }
        public int ContactCount { get; set; }
    }

    public ActivityLog Activity { get; set; } = new();

    /// <summary>
    /// Déclaration de conformité RGPD
    /// </summary>
    public string ComplianceNotice { get; set; } = "Ces données sont exportées conform au Règlement Général sur la Protection des Données (RGPD - Article 15). Cet export contient l'ensemble de vos données personnelles traitées par Kayon™.";
}

/// <summary>
/// DTO pour la demande de suppression de compte
/// Article 17 RGPD - Droit à l'effacement
/// </summary>
public class AccountDeletionRequestDto
{
    /// <summary>
    /// Raison de la suppression (optionnel)
    /// </summary>
    public string? Reason { get; set; }

    /// <summary>
    /// Commentaires supplémentaires (optionnel)
    /// </summary>
    public string? Comments { get; set; }

    /// <summary>
    /// Confirmation explicite de la suppression
    /// </summary>
    public bool ConfirmPermanentDeletion { get; set; }
}

/// <summary>
/// DTO pour la réponse de suppression de compte
/// </summary>
public class AccountDeletionResponseDto
{
    public bool Success { get; set; }
    public string Message { get; set; } = string.Empty;
    public DateTime ScheduledDeletionDate { get; set; }
    public int DaysUntilDeletion { get; set; }
    public string Note { get; set; } = "Votre compte sera définitivement supprimé après la période de désactivation de 30 jours.";
}

/// <summary>
/// DTO pour restaurer un compte supprimé
/// Articles 16-17 RGPD - Droit de rectification et d'effacement
/// </summary>
public class AccountRestorationRequestDto
{
    public string UserId { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
}

/// <summary>
/// DTO pour la réponse de restauration
/// </summary>
public class AccountRestorationResponseDto
{
    public bool Success { get; set; }
    public string Message { get; set; } = string.Empty;
    public string UserId { get; set; } = string.Empty;
    public DateTime RestoredAt { get; set; }
}

#endregion
