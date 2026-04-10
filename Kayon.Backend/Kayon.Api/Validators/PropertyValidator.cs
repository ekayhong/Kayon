using FluentValidation;
using Kayon.Api.Models;
using Kayon.Api.Localization;

namespace Kayon.Api.Validators;

/// <summary>
/// Validateur pour le modèle Property
/// Implémente des règles conditionnelles basées sur PropertyType et TransactionType
/// Support multilingue (FR/EN)
/// </summary>
public class PropertyValidator : LocalizedValidator<Property>
{
    public PropertyValidator(ILocalizationService localizationService) : base(localizationService)
    {
        // ========== VALIDATIONS GLOBALES ==========

        RuleFor(p => p.Title)
            .NotEmpty()
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.TitleRequired))
            .MaximumLength(500)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.TitleMaxLength));

        RuleFor(p => p.PropertyType)
            .IsInEnum()
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.PropertyTypeInvalid));

        RuleFor(p => p.TransactionType)
            .IsInEnum()
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.TransactionTypeInvalid));

        RuleFor(p => p.Status)
            .IsInEnum()
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.StatusInvalid));

        RuleFor(p => p.EnergyLabel)
            .NotEmpty()
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.EnergyLabelRequired))
            .Matches("^[A-Ga-g]$")
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.EnergyLabelRange));

        RuleFor(p => p.ClimateLabel)
            .NotEmpty()
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.ClimateLabelRequired))
            .Matches("^[A-Ga-g]$")
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.ClimateLabelRange));

        RuleFor(p => p.EnergyCostMinMax)
            .GreaterThanOrEqualTo(0)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.EnergyCostMinMaxNotNegative));

        RuleFor(p => p.EnergyReferenceYear)
            .InclusiveBetween(2000, DateTime.Now.Year + 1)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.EnergyReferenceYearRange));

        RuleFor(p => p.NegotiatorUserId)
            .NotEmpty()
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.NegotiatorUserIdRequired));

        RuleFor(p => p.Address)
            .NotNull()
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.AddressRequired))
            .SetValidator(new AddressValidator(localizationService));

        // ========== VALIDATIONS FINANCIÈRES ==========

        RuleFor(p => p.NetSellerPrice)
            .GreaterThan(0)
            .When(p => p.NetSellerPrice.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.NetSellerPriceGreaterThanZero));

        RuleFor(p => p.AgencyFeesIncludedPrice)
            .GreaterThan(0)
            .When(p => p.AgencyFeesIncludedPrice.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.AgencyFeesIncludedPriceGreaterThanZero));

        RuleFor(p => p.MonthlyRent)
            .GreaterThan(0)
            .When(p => p.MonthlyRent.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.MonthlyRentGreaterThanZero));

        RuleFor(p => p.MonthlyCharges)
            .GreaterThanOrEqualTo(0)
            .When(p => p.MonthlyCharges.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.MonthlyChargesNotNegative));

        RuleFor(p => p.PropertyTax)
            .GreaterThanOrEqualTo(0)
            .When(p => p.PropertyTax.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.PropertyTaxNotNegative));

        RuleFor(p => p.HousingTax)
            .GreaterThanOrEqualTo(0)
            .When(p => p.HousingTax.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.HousingTaxNotNegative));

        RuleFor(p => p.AgencyCommission)
            .GreaterThanOrEqualTo(0)
            .When(p => p.AgencyCommission.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.AgencyCommissionNotNegative));

        RuleFor(p => p.AverageAnnualCharges)
            .GreaterThanOrEqualTo(0)
            .When(p => p.AverageAnnualCharges.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.AverageAnnualChargesNotNegative));

        // ========== VALIDATIONS SURFACES ==========

        RuleFor(p => p.LivingArea)
            .GreaterThan(0)
            .When(p => p.LivingArea.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.LivingAreaGreaterThanZero));

        RuleFor(p => p.LandArea)
            .GreaterThan(0)
            .When(p => p.LandArea.HasValue && p.PropertyType == PropertyType.Land)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.LandAreaRequired));

        RuleFor(p => p.GroundFootprint)
            .NotNull()
            .When(p => p.PropertyType == PropertyType.Land)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.GroundFootprintRequired));

        RuleFor(p => p.GroundFootprint)
            .GreaterThanOrEqualTo(0)
            .When(p => p.GroundFootprint.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.GroundFootprintNotNegative));

        RuleFor(p => p.MaxHeight)
            .NotNull()
            .When(p => p.PropertyType == PropertyType.Land)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.MaxHeightRequired));

        RuleFor(p => p.MaxHeight)
            .GreaterThanOrEqualTo(0)
            .When(p => p.MaxHeight.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.MaxHeightNotNegative));

        RuleFor(p => p.SetbackDistance)
            .NotNull()
            .When(p => p.PropertyType == PropertyType.Land)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.SetbackDistanceRequired));

        RuleFor(p => p.SetbackDistance)
            .GreaterThanOrEqualTo(0)
            .When(p => p.SetbackDistance.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.SetbackDistanceNotNegative));

        RuleFor(p => p.TotalArea)
            .GreaterThan(0)
            .When(p => p.TotalArea.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.TotalAreaGreaterThanZero));

        RuleFor(p => p.LivingRoomArea)
            .GreaterThan(0)
            .When(p => p.LivingRoomArea.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.LivingRoomAreaGreaterThanZero));

        RuleFor(p => p.TerraceArea)
            .GreaterThan(0)
            .When(p => p.TerraceArea.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.TerraceAreaGreaterThanZero));

        RuleFor(p => p.GardenArea)
            .GreaterThan(0)
            .When(p => p.GardenArea.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.GardenAreaGreaterThanZero));

        // ========== VALIDATIONS CARACTÉRISTIQUES TECHNIQUES ==========

        RuleFor(p => p.RoomsCount)
            .GreaterThanOrEqualTo(1)
            .When(p => p.RoomsCount.HasValue && p.PropertyType != PropertyType.Land)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.RoomsCountMinimum))
            .Null()
            .When(p => p.PropertyType == PropertyType.Land)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.RoomsCountNotApplicable));

        RuleFor(p => p.BedroomsCount)
            .GreaterThanOrEqualTo(0)
            .When(p => p.BedroomsCount.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.BedroomsCountNotNegative))
            .LessThanOrEqualTo(p => p.RoomsCount ?? int.MaxValue)
            .When(p => p.BedroomsCount.HasValue && p.RoomsCount.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.BedroomsCountExceedsRoomsCount));

        RuleFor(p => p.BathroomsCount)
            .GreaterThanOrEqualTo(0)
            .When(p => p.BathroomsCount.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.BathroomsCountNotNegative));

        RuleFor(p => p.ShowerRoomsCount)
            .GreaterThanOrEqualTo(0)
            .When(p => p.ShowerRoomsCount.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.ShowerRoomsCountNotNegative));

        RuleFor(p => p.ToiletsCount)
            .GreaterThanOrEqualTo(0)
            .When(p => p.ToiletsCount.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.ToiletsCountNotNegative));

        RuleFor(p => p.Floor)
            .GreaterThanOrEqualTo(0)
            .When(p => p.Floor.HasValue && p.PropertyType != PropertyType.Land)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.FloorNotNegative))
            .Null()
            .When(p => p.PropertyType == PropertyType.Land)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.FloorNotApplicable));

        RuleFor(p => p.ConstructionYear)
            .GreaterThanOrEqualTo(1800)
            .When(p => p.ConstructionYear.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.ConstructionYearMinimum))
            .LessThanOrEqualTo(DateTime.Now.Year)
            .When(p => p.ConstructionYear.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.ConstructionYearNotFuture));

        RuleFor(p => p.BalconiesCount)
            .GreaterThanOrEqualTo(0)
            .When(p => p.BalconiesCount.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.BalconiesCountNotNegative));

        RuleFor(p => p.TerraceCount)
            .GreaterThanOrEqualTo(0)
            .When(p => p.TerraceCount.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.TerraceCountNotNegative));

        RuleFor(p => p.CellarsCount)
            .GreaterThanOrEqualTo(0)
            .When(p => p.CellarsCount.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.CellarsCountNotNegative));

        RuleFor(p => p.ParkingsCount)
            .GreaterThanOrEqualTo(0)
            .When(p => p.ParkingsCount.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.ParkingsCountNotNegative));

        RuleFor(p => p.GaragesCount)
            .GreaterThanOrEqualTo(0)
            .When(p => p.GaragesCount.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.GaragesCountNotNegative));

        // ========== VALIDATIONS COPROPRIÉTÉ ==========

        RuleFor(p => p.LotsCount)
            .GreaterThan(0)
            .When(p => p.IsCoProperty && p.LotsCount.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.LotsCountGreaterThanZero))
            .Null()
            .When(p => !p.IsCoProperty)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.LotsCountNotApplicable));

        RuleFor(p => p.CoproAnnualChargesQuota)
            .NotNull()
            .When(p => p.IsCoProperty)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.CoproAnnualChargesQuotaRequired));

        RuleFor(p => p.CoproAnnualChargesQuota)
            .GreaterThanOrEqualTo(0)
            .When(p => p.CoproAnnualChargesQuota.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.CoproAnnualChargesQuotaNotNegative));

        RuleFor(p => p.CoproTotalLots)
            .NotNull()
            .When(p => p.IsCoProperty)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.CoproTotalLotsRequired));

        RuleFor(p => p.CoproTotalLots)
            .GreaterThan(0)
            .When(p => p.CoproTotalLots.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.CoproTotalLotsGreaterThanZero));

        RuleFor(p => p.OngoingProcedures)
            .NotEmpty()
            .When(p => p.IsCoProperty)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.OngoingProceduresRequired));

        // ========== VALIDATIONS TYPE DE TRANSACTION ==========

        RuleFor(p => p.MonthlyRent)
            .NotNull()
            .When(p => p.TransactionType == TransactionType.Rental)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.MonthlyRentRequired))
            .GreaterThan(0)
            .When(p => p.TransactionType == TransactionType.Rental && p.MonthlyRent.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.MonthlyRentGreaterThanZero));

        RuleFor(p => p.NetSellerPrice)
            .NotNull()
            .When(p => p.TransactionType is TransactionType.Sale or TransactionType.LifeAnnuity or TransactionType.BareOwnership or TransactionType.UsufructSale)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.NetSellerPriceRequired))
            .GreaterThan(0)
            .When(p => (p.TransactionType is TransactionType.Sale or TransactionType.LifeAnnuity or TransactionType.BareOwnership or TransactionType.UsufructSale) && p.NetSellerPrice.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.NetSellerPriceGreaterThanZero));

        RuleFor(p => p.Demembrement)
            .NotNull()
            .When(p => p.TransactionType is TransactionType.LifeAnnuity or TransactionType.BareOwnership or TransactionType.UsufructSale)
            .WithMessage("Les details de demembrement sont obligatoires pour les transactions de type viager/demembrement.");

        RuleFor(p => p.Demembrement)
            .Null()
            .When(p => p.TransactionType is TransactionType.Sale or TransactionType.Rental)
            .WithMessage("Les details de demembrement ne sont pas attendus pour une vente classique ou une location.");

        RuleFor(p => p.Demembrement!.UsufructEndDate)
            .NotNull()
            .When(p => p.Demembrement != null && p.Demembrement.UsufructType == UsufructType.FixedTerm)
            .WithMessage("La date de fin d'usufruit est obligatoire pour un usufruit temporaire.");

        RuleFor(p => p.Demembrement!.UsufructHolderBirthDate)
            .NotNull()
            .When(p => p.Demembrement != null && p.Demembrement.UsufructType == UsufructType.Life)
            .WithMessage("La date de naissance de l'usufruitier est obligatoire pour un usufruit viager.");

        RuleFor(p => p.Demembrement!.UsufructPercentage)
            .InclusiveBetween(0, 100)
            .When(p => p.Demembrement?.UsufructPercentage.HasValue == true)
            .WithMessage("Le pourcentage d'usufruit doit être entre 0 et 100.");

        RuleFor(p => p.Demembrement!.BareOwnershipPercentage)
            .InclusiveBetween(0, 100)
            .When(p => p.Demembrement?.BareOwnershipPercentage.HasValue == true)
            .WithMessage("Le pourcentage de nue-propriété doit être entre 0 et 100.");

        RuleFor(p => p)
            .Must(p =>
                p.Demembrement == null ||
                !p.Demembrement.UsufructPercentage.HasValue ||
                !p.Demembrement.BareOwnershipPercentage.HasValue ||
                p.Demembrement.UsufructPercentage.Value + p.Demembrement.BareOwnershipPercentage.Value == 100)
            .WithMessage("La somme usufruit + nue-propriété doit être égale à 100.");

        RuleFor(p => p.Demembrement!.UsufructPercentage)
            .NotNull()
            .When(p => p.Demembrement != null && !p.Demembrement.UseAutomaticBareme)
            .WithMessage("Le pourcentage d'usufruit est obligatoire quand le barème automatique est désactivé.");

        RuleFor(p => p.Demembrement!.BareOwnershipPercentage)
            .NotNull()
            .When(p => p.Demembrement != null && !p.Demembrement.UseAutomaticBareme)
            .WithMessage("Le pourcentage de nue-propriété est obligatoire quand le barème automatique est désactivé.");

        // ========== VALIDATIONS VIAGER SPÉCIFIQUES ==========

        RuleFor(p => p.Demembrement!.NumberOfHeads)
            .NotNull()
            .When(p => p.TransactionType == TransactionType.LifeAnnuity)
            .WithMessage("Le nombre de têtes est obligatoire pour un viager.")
            .InclusiveBetween(1, 2)
            .When(p => p.TransactionType == TransactionType.LifeAnnuity && p.Demembrement?.NumberOfHeads.HasValue == true)
            .WithMessage("Le nombre de têtes doit être compris entre 1 et 2.");

        RuleFor(p => p.Demembrement!.Head1BirthDate)
            .NotNull()
            .When(p => p.TransactionType == TransactionType.LifeAnnuity)
            .WithMessage("La date de naissance de la tête 1 est obligatoire pour un viager.");

        RuleFor(p => p.Demembrement!.Head2BirthDate)
            .NotNull()
            .When(p => p.TransactionType == TransactionType.LifeAnnuity && p.Demembrement!.NumberOfHeads == 2)
            .WithMessage("La date de naissance de la tête 2 est obligatoire pour un viager à deux têtes.");

        RuleFor(p => p.Demembrement!.LifeAnnuityType)
            .NotNull()
            .When(p => p.TransactionType == TransactionType.LifeAnnuity)
            .WithMessage("Le type de viager est obligatoire.");

        RuleFor(p => p.Demembrement!.AnnuityIndexReference)
            .NotEmpty()
            .When(p => p.TransactionType == TransactionType.LifeAnnuity && p.Demembrement!.IsAnnuityIndexed)
            .WithMessage("La référence d'indexation est obligatoire quand la rente est indexée.");

        RuleFor(p => p.Demembrement!.AnnuityIndexPeriodicity)
            .NotNull()
            .When(p => p.TransactionType == TransactionType.LifeAnnuity && p.Demembrement!.IsAnnuityIndexed)
            .WithMessage("La périodicité d'indexation est obligatoire quand la rente est indexée.");

        RuleFor(p => p.Demembrement!.ReversibilityRate)
            .NotNull()
            .When(p => p.TransactionType == TransactionType.LifeAnnuity && p.Demembrement!.IsAnnuityReversible)
            .WithMessage("Le taux de réversibilité est obligatoire quand la réversibilité est activée.")
            .InclusiveBetween(0, 100)
            .When(p => p.TransactionType == TransactionType.LifeAnnuity && p.Demembrement!.IsAnnuityReversible && p.Demembrement!.ReversibilityRate.HasValue)
            .WithMessage("Le taux de réversibilité doit être compris entre 0 et 100.");

        RuleFor(p => p.Demembrement!.OccupantChargesResponsibility)
            .NotNull()
            .When(p => p.TransactionType == TransactionType.LifeAnnuity)
            .WithMessage("La répartition des frais occupant est obligatoire pour un viager.");

        RuleFor(p => p.Demembrement!.EstimatedLifeExpectancyYears)
            .GreaterThanOrEqualTo(0)
            .When(p => p.TransactionType == TransactionType.LifeAnnuity && p.Demembrement!.EstimatedLifeExpectancyYears.HasValue)
            .WithMessage("L'estimation d'espérance de vie ne peut pas être négative.");

        RuleFor(p => p.Demembrement!.ReferenceAge)
            .InclusiveBetween(0, 130)
            .When(p => p.TransactionType == TransactionType.LifeAnnuity && p.Demembrement!.ReferenceAge.HasValue)
            .WithMessage("L'âge de référence doit être compris entre 0 et 130.");

        // ========== VALIDATIONS NUE-PROPRIÉTÉ SPÉCIFIQUES ==========

        RuleFor(p => p.Demembrement!.DemembrementType)
            .NotNull()
            .When(p => p.TransactionType == TransactionType.BareOwnership)
            .WithMessage("Le type de démembrement est obligatoire pour une nue-propriété.");

        RuleFor(p => p.Demembrement!.UsufructDurationYears)
            .NotNull()
            .When(p => p.TransactionType == TransactionType.BareOwnership && p.Demembrement!.DemembrementType == Models.DemembrementType.TemporaryBareOwnership)
            .WithMessage("La durée d'usufruit est obligatoire pour une nue-propriété temporaire.")
            .GreaterThan(0)
            .When(p => p.TransactionType == TransactionType.BareOwnership && p.Demembrement!.DemembrementType == Models.DemembrementType.TemporaryBareOwnership && p.Demembrement!.UsufructDurationYears.HasValue)
            .WithMessage("La durée d'usufruit doit être strictement positive.");

        RuleFor(p => p.Demembrement!.PlannedUsufructEndDate)
            .NotNull()
            .When(p => p.TransactionType == TransactionType.BareOwnership && p.Demembrement!.DemembrementType == Models.DemembrementType.TemporaryBareOwnership)
            .WithMessage("La date de fin d'usufruit prévue est obligatoire pour une nue-propriété temporaire.");

        RuleFor(p => p.Demembrement!.UsufructBeneficiaryContactId)
            .NotEmpty()
            .When(p => p.TransactionType == TransactionType.BareOwnership)
            .WithMessage("Le bénéficiaire usufruit est obligatoire pour une nue-propriété.");

        RuleFor(p => p.Demembrement!.BareOwnershipBeneficiaryContactId)
            .NotEmpty()
            .When(p => p.TransactionType == TransactionType.BareOwnership)
            .WithMessage("Le bénéficiaire nue-propriété est obligatoire pour une nue-propriété.");

        RuleFor(p => p.Demembrement!.UsufructShare)
            .InclusiveBetween(0, 100)
            .When(p => p.TransactionType == TransactionType.BareOwnership && p.Demembrement!.UsufructShare.HasValue)
            .WithMessage("La quote-part usufruit doit être comprise entre 0 et 100.");

        RuleFor(p => p.Demembrement!.BareOwnershipShare)
            .InclusiveBetween(0, 100)
            .When(p => p.TransactionType == TransactionType.BareOwnership && p.Demembrement!.BareOwnershipShare.HasValue)
            .WithMessage("La quote-part nue-propriété doit être comprise entre 0 et 100.");

        RuleFor(p => p)
            .Must(p =>
                p.TransactionType != TransactionType.BareOwnership ||
                p.Demembrement == null ||
                !p.Demembrement.UsufructShare.HasValue ||
                !p.Demembrement.BareOwnershipShare.HasValue ||
                p.Demembrement.UsufructShare.Value + p.Demembrement.BareOwnershipShare.Value == 100)
            .WithMessage("La somme des quote-parts usufruit + nue-propriété doit être égale à 100.");

        // ========== VALIDATIONS USUFRUIT PUR SPÉCIFIQUES ==========

        RuleFor(p => p.Demembrement!.UsufructRightType)
            .NotNull()
            .When(p => p.TransactionType == TransactionType.UsufructSale)
            .WithMessage("Le type de droit (usufruit ou droit d'usage) est obligatoire pour une vente d'usufruit.");

        RuleFor(p => p.Demembrement!.CanRentProperty)
            .NotNull()
            .When(p => p.TransactionType == TransactionType.UsufructSale)
            .WithMessage("Le pouvoir de location doit être renseigné pour une vente d'usufruit.");

        RuleFor(p => p.Demembrement!.UsufructDurationYears)
            .NotNull()
            .When(p => p.TransactionType == TransactionType.UsufructSale && p.Demembrement!.UsufructType == UsufructType.FixedTerm)
            .WithMessage("La durée d'usufruit est obligatoire pour un usufruit temporaire.")
            .GreaterThan(0)
            .When(p => p.TransactionType == TransactionType.UsufructSale && p.Demembrement!.UsufructType == UsufructType.FixedTerm && p.Demembrement!.UsufructDurationYears.HasValue)
            .WithMessage("La durée d'usufruit doit être strictement positive.");

        // ========== VALIDATIONS LOCATION SPÉCIFIQUE APPARTEMENT ==========

        // Dépôt de garantie
        RuleFor(p => p.SecurityDeposit)
            .GreaterThanOrEqualTo(0)
            .When(p => p.TransactionType == TransactionType.Rental && p.SecurityDeposit.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.SecurityDepositNotNegative));

        // Frais d'agence location
        RuleFor(p => p.RentalAgencyFees)
            .GreaterThanOrEqualTo(0)
            .When(p => p.TransactionType == TransactionType.Rental && p.RentalAgencyFees.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.RentalAgencyFeesNotNegative));

        // Loyer minimum/maximum (location saisonnière)
        RuleFor(p => p.MinRent)
            .GreaterThan(0)
            .When(p => p.TransactionType == TransactionType.Rental && p.RentalType == Models.RentalType.Seasonal && p.MinRent.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.MinRentGreaterThanZero));

        RuleFor(p => p.MaxRent)
            .GreaterThan(p => p.MinRent ?? 0)
            .When(p => p.TransactionType == TransactionType.Rental && p.RentalType == Models.RentalType.Seasonal && p.MaxRent.HasValue && p.MinRent.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.MaxRentGreaterThanMinRent));

        // Type de location obligatoire pour les locations
        RuleFor(p => p.RentalType)
            .NotNull()
            .When(p => p.TransactionType == TransactionType.Rental)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.RentalTypeRequired));

        // Durée de location
        RuleFor(p => p.RentalDuration)
            .GreaterThan(0)
            .When(p => p.TransactionType == TransactionType.Rental && p.RentalDuration.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.RentalDurationGreaterThanZero));

        // Couchages (location saisonnière)
        RuleFor(p => p.BeddingsCount)
            .GreaterThanOrEqualTo(0)
            .When(p => p.TransactionType == TransactionType.Rental && p.RentalType == Models.RentalType.Seasonal && p.BeddingsCount.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.BeddingsCountNotNegative));

        // Occupants min/max (location saisonnière)
        RuleFor(p => p.MinOccupants)
            .GreaterThanOrEqualTo(0)
            .When(p => p.TransactionType == TransactionType.Rental && p.MinOccupants.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.MinOccupantsNotNegative));

        RuleFor(p => p.MaxOccupants)
            .GreaterThanOrEqualTo(0)
            .When(p => p.TransactionType == TransactionType.Rental && p.MaxOccupants.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.MaxOccupantsNotNegative))
            .GreaterThan(p => p.MinOccupants ?? 0)
            .When(p => p.TransactionType == TransactionType.Rental && p.MaxOccupants.HasValue && p.MinOccupants.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.MaxOccupantsGreaterThanMinOccupants));

        // ========== VALIDATIONS HONORAIRES LOCATAIRE ==========

        RuleFor(p => p.TenantPercentageRent)
            .InclusiveBetween(0, 100)
            .When(p => p.TransactionType == TransactionType.Rental && p.TenantPercentageRent.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.TenantPercentageRentRange));

        RuleFor(p => p.TenantSelectionFees)
            .GreaterThanOrEqualTo(0)
            .When(p => p.TransactionType == TransactionType.Rental && p.TenantSelectionFees.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.TenantSelectionFeesNotNegative));

        RuleFor(p => p.LeaseWritingFees)
            .GreaterThanOrEqualTo(0)
            .When(p => p.TransactionType == TransactionType.Rental && p.LeaseWritingFees.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.LeaseWritingFeesNotNegative));

        RuleFor(p => p.FileFees)
            .GreaterThanOrEqualTo(0)
            .When(p => p.TransactionType == TransactionType.Rental && p.FileFees.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.FileFeesNotNegative));

        RuleFor(p => p.InventoryFees)
            .GreaterThanOrEqualTo(0)
            .When(p => p.TransactionType == TransactionType.Rental && p.InventoryFees.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.InventoryFeesNotNegative));

        RuleFor(p => p.OtherAgencyFees)
            .GreaterThanOrEqualTo(0)
            .When(p => p.TransactionType == TransactionType.Rental && p.OtherAgencyFees.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.OtherAgencyFeesNotNegative));

        // ========== VALIDATIONS HONORAIRES BAILLEUR ==========

        RuleFor(p => p.LandlordPercentageRent)
            .InclusiveBetween(0, 100)
            .When(p => p.TransactionType == TransactionType.Rental && p.LandlordPercentageRent.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.LandlordPercentageRentRange));

        RuleFor(p => p.LandlordSelectionFees)
            .GreaterThanOrEqualTo(0)
            .When(p => p.TransactionType == TransactionType.Rental && p.LandlordSelectionFees.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.LandlordSelectionFeesNotNegative));

        RuleFor(p => p.LandlordLeaseWritingFees)
            .GreaterThanOrEqualTo(0)
            .When(p => p.TransactionType == TransactionType.Rental && p.LandlordLeaseWritingFees.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.LandlordLeaseWritingFeesNotNegative));

        RuleFor(p => p.LandlordFileFees)
            .GreaterThanOrEqualTo(0)
            .When(p => p.TransactionType == TransactionType.Rental && p.LandlordFileFees.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.LandlordFileFeesNotNegative));

        RuleFor(p => p.LandlordInventoryFees)
            .GreaterThanOrEqualTo(0)
            .When(p => p.TransactionType == TransactionType.Rental && p.LandlordInventoryFees.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.LandlordInventoryFeesNotNegative));

        RuleFor(p => p.LandlordOtherAgencyFees)
            .GreaterThanOrEqualTo(0)
            .When(p => p.TransactionType == TransactionType.Rental && p.LandlordOtherAgencyFees.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.LandlordOtherAgencyFeesNotNegative));

        RuleFor(p => p.LandlordTotalFees)
            .GreaterThanOrEqualTo(0)
            .When(p => p.TransactionType == TransactionType.Rental && p.LandlordTotalFees.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.LandlordTotalFeesNotNegative));

        // ========== VALIDATIONS SURFACES ET CARACTÉRISTIQUES VENTE ==========

        RuleFor(p => p.CadastralArea)
            .GreaterThanOrEqualTo(0)
            .When(p => p.TransactionType == TransactionType.Sale && p.PropertyType == PropertyType.House && p.CadastralArea.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.CadastralAreaNotNegative));

        RuleFor(p => p.CadastralArea)
            .Must(value => !value.HasValue)
            .When(p => (p.TransactionType != TransactionType.Sale || p.PropertyType != PropertyType.House) && p.CadastralArea.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.CadastralAreaSaleOnly));

        RuleFor(p => p.ConstructionType)
            .Must(value => string.IsNullOrWhiteSpace(value))
            .When(p => p.TransactionType != TransactionType.Sale && !string.IsNullOrWhiteSpace(p.ConstructionType))
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.ConstructionTypeSaleOnly));

        RuleFor(p => p.BuildingFloorsCount)
            .GreaterThanOrEqualTo(0)
            .When(p => p.TransactionType == TransactionType.Sale && p.PropertyType == PropertyType.Apartment && p.BuildingFloorsCount.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.BuildingFloorsCountNotNegative));

        RuleFor(p => p.BuildingFloorsCount)
            .Must(value => !value.HasValue)
            .When(p => (p.TransactionType != TransactionType.Sale || p.PropertyType != PropertyType.Apartment) && p.BuildingFloorsCount.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.BuildingFloorsCountApartmentSaleOnly));

        RuleFor(p => p.AuthorizedActivity)
            .Must(value => string.IsNullOrWhiteSpace(value))
            .When(p => (p.TransactionType != TransactionType.Sale || p.PropertyType != PropertyType.Commercial) && !string.IsNullOrWhiteSpace(p.AuthorizedActivity))
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.CommercialSaleFieldsOnly));

        RuleFor(p => p.LegalForm)
            .Must(value => string.IsNullOrWhiteSpace(value))
            .When(p => (p.TransactionType != TransactionType.Sale || p.PropertyType != PropertyType.Commercial) && !string.IsNullOrWhiteSpace(p.LegalForm))
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.CommercialSaleFieldsOnly));

        RuleFor(p => p.LeaseType)
            .Must(value => string.IsNullOrWhiteSpace(value))
            .When(p => (p.TransactionType != TransactionType.Sale || p.PropertyType != PropertyType.Commercial) && !string.IsNullOrWhiteSpace(p.LeaseType))
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.CommercialSaleFieldsOnly));

        RuleFor(p => p.ChargePeriodicity)
            .Must(value => string.IsNullOrWhiteSpace(value))
            .When(p => (p.TransactionType != TransactionType.Sale || p.PropertyType != PropertyType.Commercial) && !string.IsNullOrWhiteSpace(p.ChargePeriodicity))
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.CommercialSaleFieldsOnly));

        RuleFor(p => p.RentPeriodicity)
            .Must(value => string.IsNullOrWhiteSpace(value))
            .When(p => (p.TransactionType != TransactionType.Sale || p.PropertyType != PropertyType.Commercial) && !string.IsNullOrWhiteSpace(p.RentPeriodicity))
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.CommercialSaleFieldsOnly));

        RuleFor(p => p.PaymentFrequency)
            .Must(value => string.IsNullOrWhiteSpace(value))
            .When(p => (p.TransactionType != TransactionType.Sale || p.PropertyType != PropertyType.Commercial) && !string.IsNullOrWhiteSpace(p.PaymentFrequency))
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.CommercialSaleFieldsOnly));

        RuleFor(p => p.PropertyTaxChargedToTenant)
            .Must(value => !value.HasValue)
            .When(p => (p.TransactionType != TransactionType.Sale || p.PropertyType != PropertyType.Commercial) && p.PropertyTaxChargedToTenant.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.CommercialSaleFieldsOnly));

        // ========== VENTE TERRAIN ==========

        RuleFor(p => p.TotalFloorArea)
            .GreaterThanOrEqualTo(0)
            .When(p => p.TransactionType == TransactionType.Sale && p.PropertyType == PropertyType.Land && p.TotalFloorArea.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.TotalFloorAreaLandSaleOnly));

        RuleFor(p => p.TotalFloorArea)
            .Must(value => !value.HasValue)
            .When(p => (p.TransactionType != TransactionType.Sale || p.PropertyType != PropertyType.Land) && p.TotalFloorArea.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.TotalFloorAreaLandSaleOnly));

        RuleFor(p => p.GroundFootprintArea)
            .GreaterThanOrEqualTo(0)
            .When(p => p.TransactionType == TransactionType.Sale && p.PropertyType == PropertyType.Land && p.GroundFootprintArea.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.GroundFootprintAreaLandSaleOnly));

        RuleFor(p => p.GroundFootprintArea)
            .Must(value => !value.HasValue)
            .When(p => (p.TransactionType != TransactionType.Sale || p.PropertyType != PropertyType.Land) && p.GroundFootprintArea.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.GroundFootprintAreaLandSaleOnly));

        RuleFor(p => p.ZoneAArea)
            .GreaterThanOrEqualTo(0)
            .When(p => p.TransactionType == TransactionType.Sale && p.PropertyType == PropertyType.Land && p.ZoneAArea.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.ZoneAAreaLandSaleOnly));

        RuleFor(p => p.ZoneAArea)
            .Must(value => !value.HasValue)
            .When(p => (p.TransactionType != TransactionType.Sale || p.PropertyType != PropertyType.Land) && p.ZoneAArea.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.ZoneAAreaLandSaleOnly));

        // ========== VALIDATIONS DATES ==========

        RuleFor(p => p.AvailableDate)
            .GreaterThanOrEqualTo(DateTime.Now.Date)
            .When(p => p.AvailableDate.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.AvailableDateNotPast));

        RuleFor(p => p.ListedDate)
            .LessThanOrEqualTo(DateTime.Now)
            .When(p => p.ListedDate.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.ListedDateNotFuture));

        RuleFor(p => p.SoldDate)
            .GreaterThanOrEqualTo(p => p.ListedDate ?? DateTime.MinValue)
            .When(p => p.SoldDate.HasValue && p.ListedDate.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.SoldDateAfterListedDate));

        RuleFor(p => p.MandateStartDate)
            .NotNull()
            .When(p => p.MandateNumber != null)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.MandateStartDateRequired));

        RuleFor(p => p.MandateEndDate)
            .GreaterThan(p => p.MandateStartDate ?? DateTime.MinValue)
            .When(p => p.MandateEndDate.HasValue && p.MandateStartDate.HasValue)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.MandateEndDateAfterStartDate));

        // ========== VALIDATIONS DONNÉES MANDAT/PRIVÉES ==========

        RuleFor(p => p.MandateNumber)
            .MaximumLength(100)
            .When(p => p.MandateNumber != null)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.MandateNumberMaxLength));

        RuleFor(p => p.KeyNumber)
            .MaximumLength(100)
            .When(p => p.KeyNumber != null)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.KeyNumberMaxLength));

        RuleFor(p => p.LandRegistryReference)
            .MaximumLength(100)
            .When(p => p.LandRegistryReference != null)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.LandRegistryReferenceMaxLength));

        RuleFor(p => p.InternalCode)
            .MaximumLength(100)
            .When(p => p.InternalCode != null)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.InternalCodeMaxLength));

        // ========== VALIDATIONS ÉNERGÉTIQUES ==========

        RuleFor(p => p.EnergyDiagnosis)
            .SetValidator(new EnergyDiagnosisValidator()!)
            .When(p => p.EnergyDiagnosis != null);
    }
}

/// <summary>
/// Validateur pour Address (propriété imbriquée)
/// </summary>
public class AddressValidator : LocalizedValidator<Address>
{
    public AddressValidator(ILocalizationService localizationService) : base(localizationService)
    {
        RuleFor(a => a.Street)
            .NotEmpty()
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.AddressStreetRequired))
            .MaximumLength(255)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.AddressStreetMaxLength));

        RuleFor(a => a.PostalCode)
            .NotEmpty()
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.AddressPostalCodeRequired))
            .Matches(@"^[0-9]{5}$")
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.AddressPostalCodeFormat));

        RuleFor(a => a.City)
            .NotEmpty()
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.AddressCityRequired))
            .MaximumLength(100)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.AddressCityMaxLength));

        RuleFor(a => a.Country)
            .NotEmpty()
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.AddressCountryRequired))
            .MaximumLength(100)
            .WithMessage(context => LocalizationService.GetMessage(ValidationMessageKeys.AddressCountryMaxLength));
    }
}

/// <summary>
/// Validateur pour EnergyDiagnosis (propriété imbriquée)
/// </summary>
public class EnergyDiagnosisValidator : AbstractValidator<EnergyDiagnosis>
{
    public EnergyDiagnosisValidator()
    {
        RuleFor(e => e.EnergyClass)
            .IsInEnum()
            .WithMessage("La classe énergétique est invalide")
            .When(e => e.EnergyClass.HasValue);

        RuleFor(e => e.GesClass)
            .IsInEnum()
            .WithMessage("La classe GES est invalide")
            .When(e => e.GesClass.HasValue);
    }
}
