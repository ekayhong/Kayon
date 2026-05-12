using FluentValidation;
using Kayon.Api.DTOs;

namespace Kayon.Api.Validators;

/// <summary>
/// Validateur pour CreateUpdatePropertyDto
/// Valide les propriétés lors de la création et mise à jour via l'API
/// </summary>
public class CreateUpdatePropertyDtoValidator : AbstractValidator<CreateUpdatePropertyDto>
{
    public CreateUpdatePropertyDtoValidator()
    {
        // ========== VALIDATIONS GLOBALES ==========

        RuleFor(p => p.Title)
            .NotEmpty()
            .WithMessage("Le titre du bien est obligatoire")
            .MaximumLength(500)
            .WithMessage("Le titre ne peut pas dépasser 500 caractères");

        RuleFor(p => p.Type)
            .NotEmpty()
            .WithMessage("Le type de propriété est obligatoire");

        RuleFor(p => p.TransactionType)
            .NotEmpty()
            .WithMessage("Le type de transaction est obligatoire");

        RuleFor(p => p.Status)
            .NotEmpty()
            .WithMessage("Le statut est obligatoire");

        RuleFor(p => p.EnergyLabel)
            .NotEmpty()
            .WithMessage("L'étiquette énergie est obligatoire")
            .Matches("^[A-Ga-g]$")
            .WithMessage("L'étiquette énergie doit être comprise entre A et G");

        RuleFor(p => p.ClimateLabel)
            .NotEmpty()
            .WithMessage("L'étiquette climat est obligatoire")
            .Matches("^[A-Ga-g]$")
            .WithMessage("L'étiquette climat doit être comprise entre A et G");

        RuleFor(p => p.EnergyCostMinMax)
            .GreaterThanOrEqualTo(0)
            .WithMessage("Le coût énergétique estimé ne peut pas être négatif");

        RuleFor(p => p.EnergyReferenceYear)
            .InclusiveBetween(2000, DateTime.Now.Year + 1)
            .WithMessage("L'année de référence énergie est invalide");

        RuleFor(p => p.Address)
            .NotNull()
            .WithMessage("L'adresse est obligatoire")
            .SetValidator(new CreateUpdateAddressDtoValidator());

        // ========== VALIDATIONS FINANCIÈRES ==========

        RuleFor(p => p.NetSellerPrice)
            .GreaterThan(0)
            .When(p => p.NetSellerPrice.HasValue)
            .WithMessage("Le prix net vendeur doit être supérieur à 0");

        RuleFor(p => p.AgencyFeesIncludedPrice)
            .GreaterThan(0)
            .When(p => p.AgencyFeesIncludedPrice.HasValue)
            .WithMessage("Le prix FAI doit être supérieur à 0");

        RuleFor(p => p.MonthlyRent)
            .GreaterThan(0)
            .When(p => p.MonthlyRent.HasValue)
            .WithMessage("Le loyer mensuel doit être supérieur à 0");

        RuleFor(p => p.MonthlyCharges)
            .GreaterThanOrEqualTo(0)
            .When(p => p.MonthlyCharges.HasValue)
            .WithMessage("Les charges mensuelles ne peuvent pas être négatives");

        RuleFor(p => p.PropertyTax)
            .GreaterThanOrEqualTo(0)
            .When(p => p.PropertyTax.HasValue)
            .WithMessage("La taxe foncière ne peut pas être négative");

        RuleFor(p => p.HousingTax)
            .GreaterThanOrEqualTo(0)
            .When(p => p.HousingTax.HasValue)
            .WithMessage("La taxe d'habitation ne peut pas être négative");

        RuleFor(p => p.AgencyCommission)
            .GreaterThanOrEqualTo(0)
            .When(p => p.AgencyCommission.HasValue)
            .WithMessage("La commission agence ne peut pas être négative");

        RuleFor(p => p.AverageAnnualCharges)
            .GreaterThanOrEqualTo(0)
            .When(p => p.AverageAnnualCharges.HasValue)
            .WithMessage("Les charges annuelles ne peuvent pas être négatives");

        // ========== VALIDATIONS SURFACES ==========

        RuleFor(p => p.LivingArea)
            .GreaterThan(0)
            .When(p => p.LivingArea.HasValue)
            .WithMessage("La surface habitable doit être supérieure à 0");

        RuleFor(p => p.LandArea)
            .GreaterThan(0)
            .When(p => p.LandArea.HasValue && p.Type == "Land")
            .WithMessage("La surface du terrain est obligatoire pour un terrain");

        RuleFor(p => p.GroundFootprint)
            .NotNull()
            .When(p => p.Type == "Land")
            .WithMessage("L'emprise au sol est obligatoire pour un terrain");

        RuleFor(p => p.GroundFootprint)
            .GreaterThanOrEqualTo(0)
            .When(p => p.GroundFootprint.HasValue)
            .WithMessage("L'emprise au sol ne peut pas être négative");

        RuleFor(p => p.MaxHeight)
            .NotNull()
            .When(p => p.Type == "Land")
            .WithMessage("La hauteur maximale est obligatoire pour un terrain");

        RuleFor(p => p.MaxHeight)
            .GreaterThanOrEqualTo(0)
            .When(p => p.MaxHeight.HasValue)
            .WithMessage("La hauteur maximale ne peut pas être négative");

        RuleFor(p => p.SetbackDistance)
            .NotNull()
            .When(p => p.Type == "Land")
            .WithMessage("Le recul aux limites est obligatoire pour un terrain");

        RuleFor(p => p.SetbackDistance)
            .GreaterThanOrEqualTo(0)
            .When(p => p.SetbackDistance.HasValue)
            .WithMessage("Le recul aux limites ne peut pas être négatif");

        RuleFor(p => p.TotalArea)
            .GreaterThan(0)
            .When(p => p.TotalArea.HasValue)
            .WithMessage("La surface totale doit être supérieure à 0");

        RuleFor(p => p.LivingRoomArea)
            .GreaterThan(0)
            .When(p => p.LivingRoomArea.HasValue)
            .WithMessage("La surface du séjour doit être supérieure à 0");

        RuleFor(p => p.TerraceArea)
            .GreaterThan(0)
            .When(p => p.TerraceArea.HasValue)
            .WithMessage("La surface de la terrasse doit être supérieure à 0");

        RuleFor(p => p.GardenArea)
            .GreaterThan(0)
            .When(p => p.GardenArea.HasValue)
            .WithMessage("La surface du jardin doit être supérieure à 0");

        // ========== VALIDATIONS CARACTÉRISTIQUES TECHNIQUES ==========

        RuleFor(p => p.RoomsCount)
            .GreaterThanOrEqualTo(1)
            .When(p => p.RoomsCount.HasValue && p.Type != "Land")
            .WithMessage("Le nombre de pièces doit être au minimum 1")
            .Null()
            .When(p => p.Type == "Land")
            .WithMessage("Le nombre de pièces ne s'applique pas aux terrains");

        RuleFor(p => p.BedroomsCount)
            .GreaterThanOrEqualTo(0)
            .When(p => p.BedroomsCount.HasValue)
            .WithMessage("Le nombre de chambres ne peut pas être négatif")
            .LessThanOrEqualTo(p => p.RoomsCount ?? int.MaxValue)
            .When(p => p.BedroomsCount.HasValue && p.RoomsCount.HasValue)
            .WithMessage("Le nombre de chambres ne peut pas dépasser le nombre de pièces");

        RuleFor(p => p.BathroomsCount)
            .GreaterThanOrEqualTo(0)
            .When(p => p.BathroomsCount.HasValue)
            .WithMessage("Le nombre de salles de bain ne peut pas être négatif");

        RuleFor(p => p.ShowerRoomsCount)
            .GreaterThanOrEqualTo(0)
            .When(p => p.ShowerRoomsCount.HasValue)
            .WithMessage("Le nombre de salles de douche ne peut pas être négatif");

        RuleFor(p => p.ToiletsCount)
            .GreaterThanOrEqualTo(0)
            .When(p => p.ToiletsCount.HasValue)
            .WithMessage("Le nombre de toilets ne peut pas être négatif");

        RuleFor(p => p.Floor)
            .GreaterThanOrEqualTo(0)
            .When(p => p.Floor.HasValue && p.Type != "Land")
            .WithMessage("L'étage ne peut pas être négatif")
            .Null()
            .When(p => p.Type == "Land")
            .WithMessage("L'étage ne s'applique pas aux terrains");

        RuleFor(p => p.ConstructionYear)
            .GreaterThanOrEqualTo(1800)
            .When(p => p.ConstructionYear.HasValue)
            .WithMessage("L'année de construction doit être supérieure à 1800")
            .LessThanOrEqualTo(DateTime.Now.Year)
            .When(p => p.ConstructionYear.HasValue)
            .WithMessage("L'année de construction ne peut pas être dans le futur");

        RuleFor(p => p.BalconiesCount)
            .GreaterThanOrEqualTo(0)
            .When(p => p.BalconiesCount.HasValue)
            .WithMessage("Le nombre de balcons ne peut pas être négatif");

        RuleFor(p => p.TerraceCount)
            .GreaterThanOrEqualTo(0)
            .When(p => p.TerraceCount.HasValue)
            .WithMessage("Le nombre de terrasses ne peut pas être négatif");

        RuleFor(p => p.CellarsCount)
            .GreaterThanOrEqualTo(0)
            .When(p => p.CellarsCount.HasValue)
            .WithMessage("Le nombre de caves ne peut pas être négatif");

        RuleFor(p => p.ParkingsCount)
            .GreaterThanOrEqualTo(0)
            .When(p => p.ParkingsCount.HasValue)
            .WithMessage("Le nombre de parkings ne peut pas être négatif");

        RuleFor(p => p.GaragesCount)
            .GreaterThanOrEqualTo(0)
            .When(p => p.GaragesCount.HasValue)
            .WithMessage("Le nombre de garages ne peut pas être négatif");

        // ========== VALIDATIONS COPROPRIÉTÉ ==========

        RuleFor(p => p.LotsCount)
            .GreaterThan(0)
            .When(p => p.IsCoProperty && p.LotsCount.HasValue)
            .WithMessage("Le nombre de lots en copropriété doit être supérieur à 0")
            .Null()
            .When(p => !p.IsCoProperty)
            .WithMessage("Le nombre de lots ne s'applique que pour les copropriétés");

        RuleFor(p => p.CoproAnnualChargesQuota)
            .NotNull()
            .When(p => p.IsCoProperty)
            .WithMessage("La quote-part annuelle des charges est obligatoire en copropriété")
            .GreaterThanOrEqualTo(0)
            .When(p => p.CoproAnnualChargesQuota.HasValue)
            .WithMessage("La quote-part annuelle des charges ne peut pas être négative");

        RuleFor(p => p.CoproTotalLots)
            .NotNull()
            .When(p => p.IsCoProperty)
            .WithMessage("Le nombre total de lots est obligatoire en copropriété")
            .GreaterThan(0)
            .When(p => p.CoproTotalLots.HasValue)
            .WithMessage("Le nombre total de lots doit être supérieur à 0");

        RuleFor(p => p.OngoingProcedures)
            .NotEmpty()
            .When(p => p.IsCoProperty)
            .WithMessage("Les procédures en cours doivent être renseignées en copropriété");

        // ========== VALIDATIONS TYPE DE TRANSACTION ==========

        RuleFor(p => p.MonthlyRent)
            .NotNull()
            .When(p => p.TransactionType == "Rental")
            .WithMessage("Le loyer mensuel est obligatoire pour une location")
            .GreaterThan(0)
            .When(p => p.TransactionType == "Rental" && p.MonthlyRent.HasValue)
            .WithMessage("Le loyer mensuel doit être supérieur à 0");

        RuleFor(p => p.NetSellerPrice)
            .NotNull()
            .When(p => p.TransactionType is "Sale" or "LifeAnnuity" or "BareOwnership" or "UsufructSale")
            .WithMessage("Le prix net vendeur est obligatoire pour une vente")
            .GreaterThan(0)
            .When(p => (p.TransactionType is "Sale" or "LifeAnnuity" or "BareOwnership" or "UsufructSale") && p.NetSellerPrice.HasValue)
            .WithMessage("Le prix net vendeur doit être supérieur à 0");

        RuleFor(p => p.Demembrement)
            .NotNull()
            .When(p => p.TransactionType is "LifeAnnuity" or "BareOwnership" or "UsufructSale")
            .WithMessage("Les détails de démembrement sont obligatoires pour ce type de transaction.")
            .SetValidator(new CreateUpdateDemembrementDetailsDtoValidator()!)
            .When(p => p.Demembrement != null);

        RuleFor(p => p.Demembrement)
            .Null()
            .When(p => p.TransactionType is "Sale" or "Rental")
            .WithMessage("Les détails de démembrement ne s'appliquent pas à la vente classique ou à la location.");

        RuleFor(p => p.Demembrement!.NumberOfHeads)
            .NotNull()
            .When(p => p.TransactionType == "LifeAnnuity")
            .WithMessage("Le nombre de têtes est obligatoire pour un viager.");

        RuleFor(p => p.Demembrement!.Head1BirthDate)
            .NotNull()
            .When(p => p.TransactionType == "LifeAnnuity")
            .WithMessage("La date de naissance de la tête 1 est obligatoire pour un viager.");

        RuleFor(p => p.Demembrement!.LifeAnnuityType)
            .NotEmpty()
            .When(p => p.TransactionType == "LifeAnnuity")
            .WithMessage("Le type de viager est obligatoire.");

        RuleFor(p => p.Demembrement!.OccupantChargesResponsibility)
            .NotEmpty()
            .When(p => p.TransactionType == "LifeAnnuity")
            .WithMessage("La répartition des frais occupant est obligatoire pour un viager.");

        RuleFor(p => p.Demembrement!.DemembrementType)
            .NotEmpty()
            .When(p => p.TransactionType == "BareOwnership")
            .WithMessage("Le type de démembrement est obligatoire pour une nue-propriété.");

        RuleFor(p => p.Demembrement!.UsufructDurationYears)
            .NotNull()
            .When(p => p.TransactionType == "BareOwnership" && p.Demembrement!.DemembrementType == "TemporaryBareOwnership")
            .WithMessage("La durée d'usufruit est obligatoire pour une nue-propriété temporaire.");

        RuleFor(p => p.Demembrement!.PlannedUsufructEndDate)
            .NotNull()
            .When(p => p.TransactionType == "BareOwnership" && p.Demembrement!.DemembrementType == "TemporaryBareOwnership")
            .WithMessage("La date de fin d'usufruit prévue est obligatoire pour une nue-propriété temporaire.");

        RuleFor(p => p.Demembrement!.UsufructBeneficiaryContactId)
            .NotEmpty()
            .When(p => p.TransactionType == "BareOwnership")
            .WithMessage("Le bénéficiaire usufruit est obligatoire pour une nue-propriété.");

        RuleFor(p => p.Demembrement!.BareOwnershipBeneficiaryContactId)
            .NotEmpty()
            .When(p => p.TransactionType == "BareOwnership")
            .WithMessage("Le bénéficiaire nue-propriété est obligatoire pour une nue-propriété.");

        RuleFor(p => p.Demembrement!.UsufructRightType)
            .NotEmpty()
            .When(p => p.TransactionType == "UsufructSale")
            .WithMessage("Le type de droit est obligatoire pour une vente d'usufruit.");

        RuleFor(p => p.Demembrement!.CanRentProperty)
            .NotNull()
            .When(p => p.TransactionType == "UsufructSale")
            .WithMessage("Le pouvoir de location doit être renseigné pour une vente d'usufruit.");

        RuleFor(p => p.Demembrement!.UsufructDurationYears)
            .NotNull()
            .When(p => p.TransactionType == "UsufructSale" && p.Demembrement!.UsufructType == "FixedTerm")
            .WithMessage("La durée d'usufruit est obligatoire pour un usufruit temporaire.");

        // ========== VALIDATIONS DATES ==========

        RuleFor(p => p.AvailableDate)
            .GreaterThanOrEqualTo(DateTime.Now.Date)
            .When(p => p.AvailableDate.HasValue)
            .WithMessage("La date de disponibilité ne peut pas être dans le passé");

        RuleFor(p => p.ListedDate)
            .LessThanOrEqualTo(DateTime.Now)
            .When(p => p.ListedDate.HasValue)
            .WithMessage("La date d'entrée du bien ne peut pas être dans le futur");

        RuleFor(p => p.SoldDate)
            .GreaterThanOrEqualTo(p => p.ListedDate ?? DateTime.MinValue)
            .When(p => p.SoldDate.HasValue && p.ListedDate.HasValue)
            .WithMessage("La date de vente doit être postérieure à la date d'entrée");

        RuleFor(p => p.MandateStartDate)
            .NotNull()
            .When(p => p.MandateNumber != null)
            .WithMessage("La date de début du mandat est obligatoire si un numéro de mandat est défini");

        RuleFor(p => p.MandateEndDate)
            .GreaterThan(p => p.MandateStartDate ?? DateTime.MinValue)
            .When(p => p.MandateEndDate.HasValue && p.MandateStartDate.HasValue)
            .WithMessage("La date de fin du mandat doit être postérieure à la date de début");

        // ========== VALIDATIONS DONNÉES MANDAT/PRIVÉES ==========

        RuleFor(p => p.MandateNumber)
            .MaximumLength(100)
            .When(p => p.MandateNumber != null)
            .WithMessage("Le numéro de mandat ne peut pas dépasser 100 caractères");

        RuleFor(p => p.KeyNumber)
            .MaximumLength(100)
            .When(p => p.KeyNumber != null)
            .WithMessage("Le numéro de clé ne peut pas dépasser 100 caractères");

        RuleFor(p => p.LandRegistryReference)
            .MaximumLength(100)
            .When(p => p.LandRegistryReference != null)
            .WithMessage("La référence cadastrale ne peut pas dépasser 100 caractères");

        RuleFor(p => p.InternalCode)
            .MaximumLength(100)
            .When(p => p.InternalCode != null)
            .WithMessage("Le code interne ne peut pas dépasser 100 caractères");

        // ========== VALIDATIONS ÉNERGÉTIQUES ==========

        RuleFor(p => p.EnergyDiagnosis)
            .SetValidator(new CreateUpdateEnergyDiagnosisDtoValidator()!)
            .When(p => p.EnergyDiagnosis != null);

        // ========== VALIDATIONS PIÈCES ==========

        RuleForEach(p => p.RoomDetails)
            .SetValidator(new CreateUpdateRoomDtoDtoValidator())
            .When(p => p.RoomDetails != null && p.RoomDetails.Any() && p.Type != "Land");
    }
}

public class CreateUpdateDemembrementDetailsDtoValidator : AbstractValidator<CreateUpdateDemembrementDetailsDto>
{
    public CreateUpdateDemembrementDetailsDtoValidator()
    {
        RuleFor(d => d.UsufructType)
            .NotEmpty()
            .WithMessage("Le type d'usufruit est obligatoire")
            .Must(v => v is "Life" or "FixedTerm")
            .WithMessage("Le type d'usufruit doit être Life ou FixedTerm.");

        RuleFor(d => d.UsufructEndDate)
            .NotNull()
            .When(d => d.UsufructType == "FixedTerm")
            .WithMessage("La date de fin d'usufruit est obligatoire pour un usufruit à terme.");

        RuleFor(d => d.UsufructHolderBirthDate)
            .NotNull()
            .When(d => d.UsufructType == "Life")
            .WithMessage("La date de naissance de l'usufruitier est obligatoire pour un usufruit viager.");

        RuleFor(d => d.UsufructPercentage)
            .InclusiveBetween(0, 100)
            .When(d => d.UsufructPercentage.HasValue)
            .WithMessage("Le pourcentage d'usufruit doit être entre 0 et 100.");

        RuleFor(d => d.BareOwnershipPercentage)
            .InclusiveBetween(0, 100)
            .When(d => d.BareOwnershipPercentage.HasValue)
            .WithMessage("Le pourcentage de nue-propriété doit être entre 0 et 100.");

        RuleFor(d => d)
            .Must(d =>
                !d.UsufructPercentage.HasValue ||
                !d.BareOwnershipPercentage.HasValue ||
                d.UsufructPercentage.Value + d.BareOwnershipPercentage.Value == 100)
            .WithMessage("La somme usufruit + nue-propriété doit être égale à 100.");

        RuleFor(d => d.UsufructPercentage)
            .NotNull()
            .When(d => !d.UseAutomaticBareme)
            .WithMessage("Le pourcentage d'usufruit est obligatoire quand le barème automatique est désactivé.");

        RuleFor(d => d.BareOwnershipPercentage)
            .NotNull()
            .When(d => !d.UseAutomaticBareme)
            .WithMessage("Le pourcentage de nue-propriété est obligatoire quand le barème automatique est désactivé.");

        RuleFor(d => d.FullOwnershipValue)
            .GreaterThanOrEqualTo(0)
            .When(d => d.FullOwnershipValue.HasValue)
            .WithMessage("La valeur en pleine propriété ne peut pas être négative.");

        RuleFor(d => d.UsufructValue)
            .GreaterThanOrEqualTo(0)
            .When(d => d.UsufructValue.HasValue)
            .WithMessage("La valeur d'usufruit ne peut pas être négative.");

        RuleFor(d => d.BareOwnershipValue)
            .GreaterThanOrEqualTo(0)
            .When(d => d.BareOwnershipValue.HasValue)
            .WithMessage("La valeur de nue-propriété ne peut pas être négative.");

        RuleFor(d => d.BouquetAmount)
            .GreaterThanOrEqualTo(0)
            .When(d => d.BouquetAmount.HasValue)
            .WithMessage("Le bouquet ne peut pas être négatif.");

        RuleFor(d => d.MonthlyAnnuity)
            .GreaterThanOrEqualTo(0)
            .When(d => d.MonthlyAnnuity.HasValue)
            .WithMessage("La rente mensuelle ne peut pas être négative.");

        RuleFor(d => d.NumberOfHeads)
            .InclusiveBetween(1, 2)
            .When(d => d.NumberOfHeads.HasValue)
            .WithMessage("Le nombre de têtes doit être compris entre 1 et 2.");

        RuleFor(d => d.LifeAnnuityType)
            .Must(v => v is null or "Occupied" or "Free" or "TermSale")
            .WithMessage("Le type de viager est invalide.");

        RuleFor(d => d.AnnuityIndexPeriodicity)
            .Must(v => v is null or "Monthly" or "Quarterly" or "Yearly")
            .WithMessage("La périodicité d'indexation est invalide.");

        RuleFor(d => d.ReversibilityRate)
            .InclusiveBetween(0, 100)
            .When(d => d.ReversibilityRate.HasValue)
            .WithMessage("Le taux de réversibilité doit être compris entre 0 et 100.");

        RuleFor(d => d.OccupantChargesResponsibility)
            .Must(v => v is null or "Seller" or "Buyer" or "Shared")
            .WithMessage("La répartition des frais occupant est invalide.");

        RuleFor(d => d.EstimatedLifeExpectancyYears)
            .GreaterThanOrEqualTo(0)
            .When(d => d.EstimatedLifeExpectancyYears.HasValue)
            .WithMessage("L'estimation d'espérance de vie ne peut pas être négative.");

        RuleFor(d => d.ReferenceAge)
            .InclusiveBetween(0, 130)
            .When(d => d.ReferenceAge.HasValue)
            .WithMessage("L'âge de référence doit être compris entre 0 et 130.");

        RuleFor(d => d.DemembrementType)
            .Must(v => v is null or "TemporaryBareOwnership" or "LifeLinked" or "FullOwnership")
            .WithMessage("Le type de démembrement est invalide.");

        RuleFor(d => d.UsufructDurationYears)
            .GreaterThanOrEqualTo(0)
            .When(d => d.UsufructDurationYears.HasValue)
            .WithMessage("La durée d'usufruit ne peut pas être négative.");

        RuleFor(d => d.UsufructShare)
            .InclusiveBetween(0, 100)
            .When(d => d.UsufructShare.HasValue)
            .WithMessage("La quote-part usufruit doit être comprise entre 0 et 100.");

        RuleFor(d => d.BareOwnershipShare)
            .InclusiveBetween(0, 100)
            .When(d => d.BareOwnershipShare.HasValue)
            .WithMessage("La quote-part nue-propriété doit être comprise entre 0 et 100.");

        RuleFor(d => d)
            .Must(d =>
                !d.UsufructShare.HasValue ||
                !d.BareOwnershipShare.HasValue ||
                d.UsufructShare.Value + d.BareOwnershipShare.Value == 100)
            .WithMessage("La somme des quote-parts usufruit + nue-propriété doit être égale à 100.");

        RuleFor(d => d.UsufructRightType)
            .Must(v => v is null or "Usufruct" or "RightOfUseAndHabitation")
            .WithMessage("Le type de droit usufruit est invalide.");

        RuleFor(d => d)
            .Must(d => !d.IsAnnuityIndexed || !string.IsNullOrWhiteSpace(d.AnnuityIndexReference))
            .WithMessage("La référence d'indexation est obligatoire quand la rente est indexée.");

        RuleFor(d => d)
            .Must(d => !d.IsAnnuityIndexed || !string.IsNullOrWhiteSpace(d.AnnuityIndexPeriodicity))
            .WithMessage("La périodicité d'indexation est obligatoire quand la rente est indexée.");

        RuleFor(d => d)
            .Must(d => !d.IsAnnuityReversible || d.ReversibilityRate.HasValue)
            .WithMessage("Le taux de réversibilité est obligatoire quand la réversibilité est activée.");

        RuleFor(d => d)
            .Must(d => d.NumberOfHeads != 2 || d.Head2BirthDate.HasValue)
            .WithMessage("La date de naissance de la tête 2 est obligatoire pour un viager à deux têtes.");
    }
}

/// <summary>
/// Validateur pour CreateUpdateAddressDto
/// </summary>
public class CreateUpdateAddressDtoValidator : AbstractValidator<CreateUpdateAddressDto>
{
    public CreateUpdateAddressDtoValidator()
    {
        RuleFor(a => a.Street)
            .NotEmpty()
            .WithMessage("La rue est obligatoire")
            .MaximumLength(255)
            .WithMessage("La rue ne peut pas dépasser 255 caractères");

        RuleFor(a => a.PostalCode)
            .NotEmpty()
            .WithMessage("Le code postal est obligatoire")
            .Matches(@"^[0-9]{5}$")
            .WithMessage("Le code postal doit être au format français (5 chiffres)");

        RuleFor(a => a.City)
            .NotEmpty()
            .WithMessage("La ville est obligatoire")
            .MaximumLength(100)
            .WithMessage("La ville ne peut pas dépasser 100 caractères");

        RuleFor(a => a.Country)
            .NotEmpty()
            .WithMessage("Le pays est obligatoire")
            .MaximumLength(100)
            .WithMessage("Le pays ne peut pas dépasser 100 caractères");
    }
}

/// <summary>
/// Validateur pour CreateUpdateEnergyDiagnosisDto
/// </summary>
public class CreateUpdateEnergyDiagnosisDtoValidator : AbstractValidator<CreateUpdateEnergyDiagnosisDto>
{
    public CreateUpdateEnergyDiagnosisDtoValidator()
    {
        RuleFor(e => e.EnergyClass)
            .NotEmpty()
            .When(e => e.EnergyClass != null)
            .WithMessage("La classe énergétique est requise si spécifiée");

        RuleFor(e => e.GesClass)
            .NotEmpty()
            .When(e => e.GesClass != null)
            .WithMessage("La classe GES est requise si spécifiée");
    }
}

/// <summary>
/// Validateur pour CreateUpdateRoomDto
/// </summary>
public class CreateUpdateRoomDtoDtoValidator : AbstractValidator<CreateUpdateRoomDto>
{
    public CreateUpdateRoomDtoDtoValidator()
    {
        RuleFor(r => r.Name)
            .NotEmpty()
            .WithMessage("Le nom de la pièce est obligatoire")
            .MaximumLength(100)
            .WithMessage("Le nom de la pièce ne peut pas dépasser 100 caractères");

        RuleFor(r => r.Surface)
            .GreaterThan(0)
            .WithMessage("La surface de la pièce doit être supérieure à 0");
    }
}
