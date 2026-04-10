namespace Kayon.Api.Localization;

/// <summary>
/// Services de localisation pour les messages de validation
/// Fournit les traductions selon la culture (fr-FR, en-US, etc.)
/// </summary>
public interface ILocalizationService
{
    /// <summary>
    /// Obtient un message traduit selon la clé et la culture
    /// </summary>
    string GetMessage(string key, string? culture = null);

    /// <summary>
    /// Définit la culture courante pour la requête
    /// </summary>
    void SetCulture(string culture);

    /// <summary>
    /// Obtient la culture courante
    /// </summary>
    string GetCulture();
}

/// <summary>
/// Implémentation du service de localisation
/// Supporte le français (fr, fr-FR) et l'anglais (en, en-US)
/// </summary>
public class LocalizationService : ILocalizationService
{
    private string _culture = "fr-FR"; // Culture par défaut

    // Dictionnaire des traductions
    private static readonly Dictionary<string, Dictionary<string, string>> Translations = new()
    {
        // ========== FRANÇAIS ==========
        {
            "fr", new Dictionary<string, string>
            {
                // GLOBALES
                [ValidationMessageKeys.TitleRequired] = "Le titre du bien est obligatoire",
                [ValidationMessageKeys.TitleMaxLength] = "Le titre ne peut pas dépasser 500 caractères",
                [ValidationMessageKeys.PropertyTypeInvalid] = "Le type de propriété est invalide",
                [ValidationMessageKeys.TransactionTypeInvalid] = "Le type de transaction est invalide",
                [ValidationMessageKeys.PropertyTypeReadOnlyOnEdit] = "Le type de bien ne peut pas etre modifie en edition",
                [ValidationMessageKeys.TransactionTypeReadOnlyOnEdit] = "Le type de transaction ne peut pas etre modifie en edition",
                [ValidationMessageKeys.StatusInvalid] = "Le statut est invalide",
                [ValidationMessageKeys.NegotiatorUserIdRequired] = "Un négociateur doit être assigné au bien",
                [ValidationMessageKeys.AddressRequired] = "L'adresse est obligatoire",

                // FINANCIÈRES
                [ValidationMessageKeys.NetSellerPriceGreaterThanZero] = "Le prix net vendeur doit être supérieur à 0",
                [ValidationMessageKeys.AgencyFeesIncludedPriceGreaterThanZero] = "Le prix FAI doit être supérieur à 0",
                [ValidationMessageKeys.MonthlyRentGreaterThanZero] = "Le loyer mensuel doit être supérieur à 0",
                [ValidationMessageKeys.MonthlyChargesNotNegative] = "Les charges mensuelles ne peuvent pas être négatives",
                [ValidationMessageKeys.PropertyTaxNotNegative] = "La taxe foncière ne peut pas être négative",
                [ValidationMessageKeys.HousingTaxNotNegative] = "La taxe d'habitation ne peut pas être négative",
                [ValidationMessageKeys.AgencyCommissionNotNegative] = "La commission agence ne peut pas être négative",
                [ValidationMessageKeys.AverageAnnualChargesNotNegative] = "Les charges annuelles ne peuvent pas être négatives",

                // SURFACES
                [ValidationMessageKeys.LivingAreaGreaterThanZero] = "La surface habitable doit être supérieure à 0",
                [ValidationMessageKeys.LandAreaRequired] = "La surface du terrain est obligatoire pour un terrain",
                [ValidationMessageKeys.GroundFootprintRequired] = "L'emprise au sol est obligatoire pour un terrain",
                [ValidationMessageKeys.GroundFootprintNotNegative] = "L'emprise au sol ne peut pas être négative",
                [ValidationMessageKeys.MaxHeightRequired] = "La hauteur maximale est obligatoire pour un terrain",
                [ValidationMessageKeys.MaxHeightNotNegative] = "La hauteur maximale ne peut pas être négative",
                [ValidationMessageKeys.SetbackDistanceRequired] = "Le recul aux limites est obligatoire pour un terrain",
                [ValidationMessageKeys.SetbackDistanceNotNegative] = "Le recul aux limites ne peut pas être négatif",
                [ValidationMessageKeys.TotalAreaGreaterThanZero] = "La surface totale doit être supérieure à 0",
                [ValidationMessageKeys.LivingRoomAreaGreaterThanZero] = "La surface du séjour doit être supérieure à 0",
                [ValidationMessageKeys.TerraceAreaGreaterThanZero] = "La surface de la terrasse doit être supérieure à 0",
                [ValidationMessageKeys.GardenAreaGreaterThanZero] = "La surface du jardin doit être supérieure à 0",

                // CARACTÉRISTIQUES TECHNIQUES
                [ValidationMessageKeys.RoomsCountMinimum] = "Le nombre de pièces doit être au minimum 1",
                [ValidationMessageKeys.RoomsCountNotApplicable] = "Le nombre de pièces ne s'applique pas aux terrains",
                [ValidationMessageKeys.BedroomsCountNotNegative] = "Le nombre de chambres ne peut pas être négatif",
                [ValidationMessageKeys.BedroomsCountExceedsRoomsCount] = "Le nombre de chambres ne peut pas dépasser le nombre de pièces",
                [ValidationMessageKeys.BathroomsCountNotNegative] = "Le nombre de salles de bain ne peut pas être négatif",
                [ValidationMessageKeys.ShowerRoomsCountNotNegative] = "Le nombre de salles de douche ne peut pas être négatif",
                [ValidationMessageKeys.ToiletsCountNotNegative] = "Le nombre de toilets ne peut pas être négatif",
                [ValidationMessageKeys.FloorNotNegative] = "L'étage ne peut pas être négatif",
                [ValidationMessageKeys.FloorNotApplicable] = "L'étage ne s'applique pas aux terrains",
                [ValidationMessageKeys.ConstructionYearMinimum] = "L'année de construction doit être supérieure à 1800",
                [ValidationMessageKeys.ConstructionYearNotFuture] = "L'année de construction ne peut pas être dans le futur",
                [ValidationMessageKeys.BalconiesCountNotNegative] = "Le nombre de balcons ne peut pas être négatif",
                [ValidationMessageKeys.TerraceCountNotNegative] = "Le nombre de terrasses ne peut pas être négatif",
                [ValidationMessageKeys.CellarsCountNotNegative] = "Le nombre de caves ne peut pas être négatif",
                [ValidationMessageKeys.ParkingsCountNotNegative] = "Le nombre de parkings ne peut pas être négatif",
                [ValidationMessageKeys.GaragesCountNotNegative] = "Le nombre de garages ne peut pas être négatif",

                // COPROPRIÉTÉ
                [ValidationMessageKeys.LotsCountGreaterThanZero] = "Le nombre de lots en copropriété doit être supérieur à 0",
                [ValidationMessageKeys.LotsCountNotApplicable] = "Le nombre de lots ne s'applique que pour les copropriétés",
                [ValidationMessageKeys.CoproAnnualChargesQuotaRequired] = "La quote-part annuelle des charges est obligatoire en copropriété",
                [ValidationMessageKeys.CoproAnnualChargesQuotaNotNegative] = "La quote-part annuelle des charges ne peut pas être négative",
                [ValidationMessageKeys.CoproTotalLotsRequired] = "Le nombre total de lots est obligatoire en copropriété",
                [ValidationMessageKeys.CoproTotalLotsGreaterThanZero] = "Le nombre total de lots doit être supérieur à 0",
                [ValidationMessageKeys.OngoingProceduresRequired] = "Les procédures en cours doivent être renseignées en copropriété",

                // TRANSACTION
                [ValidationMessageKeys.MonthlyRentRequired] = "Le loyer mensuel est obligatoire pour une location",
                [ValidationMessageKeys.NetSellerPriceRequired] = "Le prix net vendeur est obligatoire pour une vente",
                [ValidationMessageKeys.EnergyLabelRequired] = "L'étiquette énergie est obligatoire",
                [ValidationMessageKeys.EnergyLabelRange] = "L'étiquette énergie doit être comprise entre A et G",
                [ValidationMessageKeys.ClimateLabelRequired] = "L'étiquette climat est obligatoire",
                [ValidationMessageKeys.ClimateLabelRange] = "L'étiquette climat doit être comprise entre A et G",
                [ValidationMessageKeys.EnergyCostMinMaxRequired] = "Le coût énergétique estimé est obligatoire",
                [ValidationMessageKeys.EnergyCostMinMaxNotNegative] = "Le coût énergétique estimé ne peut pas être négatif",
                [ValidationMessageKeys.EnergyReferenceYearRequired] = "L'année de référence énergie est obligatoire",
                [ValidationMessageKeys.EnergyReferenceYearRange] = "L'année de référence énergie est invalide",

                // LOCATION SPÉCIFIQUE
                [ValidationMessageKeys.SecurityDepositNotNegative] = "Le dépôt de garantie ne peut pas être négatif",
                [ValidationMessageKeys.RentalAgencyFeesNotNegative] = "Les frais d'agence location ne peuvent pas être négatifs",
                [ValidationMessageKeys.MinRentRequired] = "Le loyer minimum est obligatoire pour une location saisonnière",
                [ValidationMessageKeys.MinRentGreaterThanZero] = "Le loyer minimum doit être supérieur à 0",
                [ValidationMessageKeys.MaxRentRequired] = "Le loyer maximum est obligatoire pour une location saisonnière",
                [ValidationMessageKeys.MaxRentGreaterThanMinRent] = "Le loyer maximum doit être supérieur au loyer minimum",
                [ValidationMessageKeys.RentalTypeRequired] = "Le type de location est obligatoire pour une location",
                [ValidationMessageKeys.RentalDurationGreaterThanZero] = "La durée de location doit être supérieure à 0",
                [ValidationMessageKeys.BeddingsCountNotNegative] = "Le nombre de couchages ne peut pas être négatif",
                [ValidationMessageKeys.MinOccupantsNotNegative] = "Le nombre minimum d'occupants ne peut pas être négatif",
                [ValidationMessageKeys.MaxOccupantsNotNegative] = "Le nombre maximum d'occupants ne peut pas être négatif",
                [ValidationMessageKeys.MaxOccupantsGreaterThanMinOccupants] = "Le nombre maximum d'occupants doit être supérieur au minimum",
                
                // Honoraires locataire
                [ValidationMessageKeys.TenantPercentageRentRange] = "Le pourcentage du loyer (locataire) doit être entre 0 et 100",
                [ValidationMessageKeys.TenantSelectionFeesNotNegative] = "Les frais de sélection du locataire ne peuvent pas être négatifs",
                [ValidationMessageKeys.LeaseWritingFeesNotNegative] = "Les frais de rédaction du bail ne peuvent pas être négatifs",
                [ValidationMessageKeys.FileFeesNotNegative] = "Les frais de constitution de dossier ne peuvent pas être négatifs",
                [ValidationMessageKeys.InventoryFeesNotNegative] = "Les frais d'état des lieux ne peuvent pas être négatifs",
                [ValidationMessageKeys.OtherAgencyFeesNotNegative] = "Les autres frais d'agence ne peuvent pas être négatifs",
                
                // Honoraires bailleur
                [ValidationMessageKeys.LandlordPercentageRentRange] = "Le pourcentage du loyer (bailleur) doit être entre 0 et 100",
                [ValidationMessageKeys.LandlordSelectionFeesNotNegative] = "Les frais de sélection du locataire (bailleur) ne peuvent pas être négatifs",
                [ValidationMessageKeys.LandlordLeaseWritingFeesNotNegative] = "Les frais de rédaction du bail (bailleur) ne peuvent pas être négatifs",
                [ValidationMessageKeys.LandlordFileFeesNotNegative] = "Les frais de constitution de dossier (bailleur) ne peuvent pas être négatifs",
                [ValidationMessageKeys.LandlordInventoryFeesNotNegative] = "Les frais d'état des lieux (bailleur) ne peuvent pas être négatifs",
                [ValidationMessageKeys.LandlordOtherAgencyFeesNotNegative] = "Les autres frais d'agence (bailleur) ne peuvent pas être négatifs",
                [ValidationMessageKeys.LandlordTotalFeesNotNegative] = "Le total des honoraires (bailleur) ne peut pas être négatif",

                // SURFACES ET CARACTÉRISTIQUES VENTE
                [ValidationMessageKeys.CadastralAreaNotNegative] = "La surface cadastrale ne peut pas être négative",
                [ValidationMessageKeys.CadastralAreaSaleOnly] = "La surface cadastrale est disponible uniquement pour une vente maison",
                [ValidationMessageKeys.ConstructionTypeSaleOnly] = "Le type de construction est disponible uniquement pour une vente",
                [ValidationMessageKeys.BuildingFloorsCountNotNegative] = "Le nombre total d'étages ne peut pas être négatif",
                [ValidationMessageKeys.BuildingFloorsCountApartmentSaleOnly] = "Le nombre total d'étages est disponible uniquement pour une vente appartement",
                [ValidationMessageKeys.CommercialSaleFieldsOnly] = "Ces informations sont disponibles uniquement pour une vente commerce",
                [ValidationMessageKeys.TotalFloorAreaLandSaleOnly] = "La surface plancher est disponible uniquement pour une vente terrain",
                [ValidationMessageKeys.GroundFootprintAreaLandSaleOnly] = "L'emprise au sol est disponible uniquement pour une vente terrain",
                [ValidationMessageKeys.ZoneAAreaLandSaleOnly] = "La surface zone A est disponible uniquement pour une vente terrain",

                // DATES
                [ValidationMessageKeys.AvailableDateNotPast] = "La date de disponibilité ne peut pas être dans le passé",
                [ValidationMessageKeys.ListedDateNotFuture] = "La date d'entrée du bien ne peut pas être dans le futur",
                [ValidationMessageKeys.SoldDateAfterListedDate] = "La date de vente doit être postérieure à la date d'entrée",
                [ValidationMessageKeys.MandateStartDateRequired] = "La date de début du mandat est obligatoire si un numéro de mandat est défini",
                [ValidationMessageKeys.MandateEndDateAfterStartDate] = "La date de fin du mandat doit être postérieure à la date de début",

                // DONNÉES MANDAT/PRIVÉES
                [ValidationMessageKeys.MandateNumberMaxLength] = "Le numéro de mandat ne peut pas dépasser 100 caractères",
                [ValidationMessageKeys.KeyNumberMaxLength] = "Le numéro de clé ne peut pas dépasser 100 caractères",
                [ValidationMessageKeys.LandRegistryReferenceMaxLength] = "La référence cadastrale ne peut pas dépasser 100 caractères",
                [ValidationMessageKeys.InternalCodeMaxLength] = "Le code interne ne peut pas dépasser 100 caractères",

                // ADDRESS
                [ValidationMessageKeys.AddressStreetRequired] = "La rue est obligatoire",
                [ValidationMessageKeys.AddressStreetMaxLength] = "La rue ne peut pas dépasser 255 caractères",
                [ValidationMessageKeys.AddressPostalCodeRequired] = "Le code postal est obligatoire",
                [ValidationMessageKeys.AddressPostalCodeFormat] = "Le code postal doit être au format français (5 chiffres)",
                [ValidationMessageKeys.AddressCityRequired] = "La ville est obligatoire",
                [ValidationMessageKeys.AddressCityMaxLength] = "La ville ne peut pas dépasser 100 caractères",
                [ValidationMessageKeys.AddressCountryRequired] = "Le pays est obligatoire",
                [ValidationMessageKeys.AddressCountryMaxLength] = "Le pays ne peut pas dépasser 100 caractères",

                // ROOM
                [ValidationMessageKeys.RoomNameRequired] = "Le nom de la pièce est obligatoire",
                [ValidationMessageKeys.RoomNameMaxLength] = "Le nom de la pièce ne peut pas dépasser 100 caractères",
                [ValidationMessageKeys.RoomSurfaceGreaterThanZero] = "La surface de la pièce doit être supérieure à 0",
                [ValidationMessageKeys.RoomDetailsRequired] = "Au moins une pièce est obligatoire pour ce type de bien",
            }
        },

        // ========== ANGLAIS ==========
        {
            "en", new Dictionary<string, string>
            {
                // GLOBAL
                [ValidationMessageKeys.TitleRequired] = "Property title is required",
                [ValidationMessageKeys.TitleMaxLength] = "Title cannot exceed 500 characters",
                [ValidationMessageKeys.PropertyTypeInvalid] = "Property type is invalid",
                [ValidationMessageKeys.TransactionTypeInvalid] = "Transaction type is invalid",
                [ValidationMessageKeys.PropertyTypeReadOnlyOnEdit] = "Property type cannot be changed while editing",
                [ValidationMessageKeys.TransactionTypeReadOnlyOnEdit] = "Transaction type cannot be changed while editing",
                [ValidationMessageKeys.StatusInvalid] = "Status is invalid",
                [ValidationMessageKeys.NegotiatorUserIdRequired] = "A negotiator must be assigned to the property",
                [ValidationMessageKeys.AddressRequired] = "Address is required",

                // FINANCIAL
                [ValidationMessageKeys.NetSellerPriceGreaterThanZero] = "Net seller price must be greater than 0",
                [ValidationMessageKeys.AgencyFeesIncludedPriceGreaterThanZero] = "Agency fees included price must be greater than 0",
                [ValidationMessageKeys.MonthlyRentGreaterThanZero] = "Monthly rent must be greater than 0",
                [ValidationMessageKeys.MonthlyChargesNotNegative] = "Monthly charges cannot be negative",
                [ValidationMessageKeys.PropertyTaxNotNegative] = "Property tax cannot be negative",
                [ValidationMessageKeys.HousingTaxNotNegative] = "Housing tax cannot be negative",
                [ValidationMessageKeys.AgencyCommissionNotNegative] = "Agency commission cannot be negative",
                [ValidationMessageKeys.AverageAnnualChargesNotNegative] = "Average annual charges cannot be negative",

                // SURFACES
                [ValidationMessageKeys.LivingAreaGreaterThanZero] = "Living area must be greater than 0",
                [ValidationMessageKeys.LandAreaRequired] = "Land area is required for land type properties",
                [ValidationMessageKeys.GroundFootprintRequired] = "Ground footprint is required for land properties",
                [ValidationMessageKeys.GroundFootprintNotNegative] = "Ground footprint cannot be negative",
                [ValidationMessageKeys.MaxHeightRequired] = "Maximum height is required for land properties",
                [ValidationMessageKeys.MaxHeightNotNegative] = "Maximum height cannot be negative",
                [ValidationMessageKeys.SetbackDistanceRequired] = "Setback distance is required for land properties",
                [ValidationMessageKeys.SetbackDistanceNotNegative] = "Setback distance cannot be negative",
                [ValidationMessageKeys.TotalAreaGreaterThanZero] = "Total area must be greater than 0",
                [ValidationMessageKeys.LivingRoomAreaGreaterThanZero] = "Living room area must be greater than 0",
                [ValidationMessageKeys.TerraceAreaGreaterThanZero] = "Terrace area must be greater than 0",
                [ValidationMessageKeys.GardenAreaGreaterThanZero] = "Garden area must be greater than 0",

                // TECHNICAL CHARACTERISTICS
                [ValidationMessageKeys.RoomsCountMinimum] = "Number of rooms must be at least 1",
                [ValidationMessageKeys.RoomsCountNotApplicable] = "Number of rooms does not apply to land",
                [ValidationMessageKeys.BedroomsCountNotNegative] = "Number of bedrooms cannot be negative",
                [ValidationMessageKeys.BedroomsCountExceedsRoomsCount] = "Number of bedrooms cannot exceed number of rooms",
                [ValidationMessageKeys.BathroomsCountNotNegative] = "Number of bathrooms cannot be negative",
                [ValidationMessageKeys.ShowerRoomsCountNotNegative] = "Number of shower rooms cannot be negative",
                [ValidationMessageKeys.ToiletsCountNotNegative] = "Number of toilets cannot be negative",
                [ValidationMessageKeys.FloorNotNegative] = "Floor cannot be negative",
                [ValidationMessageKeys.FloorNotApplicable] = "Floor does not apply to land",
                [ValidationMessageKeys.ConstructionYearMinimum] = "Construction year must be greater than 1800",
                [ValidationMessageKeys.ConstructionYearNotFuture] = "Construction year cannot be in the future",
                [ValidationMessageKeys.BalconiesCountNotNegative] = "Number of balconies cannot be negative",
                [ValidationMessageKeys.TerraceCountNotNegative] = "Number of terraces cannot be negative",
                [ValidationMessageKeys.CellarsCountNotNegative] = "Number of cellars cannot be negative",
                [ValidationMessageKeys.ParkingsCountNotNegative] = "Number of parkings cannot be negative",
                [ValidationMessageKeys.GaragesCountNotNegative] = "Number of garages cannot be negative",

                // CO-PROPERTY
                [ValidationMessageKeys.LotsCountGreaterThanZero] = "Number of lots must be greater than 0",
                [ValidationMessageKeys.LotsCountNotApplicable] = "Number of lots only applies to co-properties",
                [ValidationMessageKeys.CoproAnnualChargesQuotaRequired] = "Annual charges quota is required for co-properties",
                [ValidationMessageKeys.CoproAnnualChargesQuotaNotNegative] = "Annual charges quota cannot be negative",
                [ValidationMessageKeys.CoproTotalLotsRequired] = "Total lots count is required for co-properties",
                [ValidationMessageKeys.CoproTotalLotsGreaterThanZero] = "Total lots count must be greater than 0",
                [ValidationMessageKeys.OngoingProceduresRequired] = "Ongoing procedures must be provided for co-properties",

                // TRANSACTION
                [ValidationMessageKeys.MonthlyRentRequired] = "Monthly rent is required for rental",
                [ValidationMessageKeys.NetSellerPriceRequired] = "Net seller price is required for sale",
                [ValidationMessageKeys.EnergyLabelRequired] = "Energy label is required",
                [ValidationMessageKeys.EnergyLabelRange] = "Energy label must be between A and G",
                [ValidationMessageKeys.ClimateLabelRequired] = "Climate label is required",
                [ValidationMessageKeys.ClimateLabelRange] = "Climate label must be between A and G",
                [ValidationMessageKeys.EnergyCostMinMaxRequired] = "Estimated annual energy cost is required",
                [ValidationMessageKeys.EnergyCostMinMaxNotNegative] = "Estimated annual energy cost cannot be negative",
                [ValidationMessageKeys.EnergyReferenceYearRequired] = "Energy reference year is required",
                [ValidationMessageKeys.EnergyReferenceYearRange] = "Energy reference year is invalid",

                // RENTAL SPECIFIC
                [ValidationMessageKeys.SecurityDepositNotNegative] = "Security deposit cannot be negative",
                [ValidationMessageKeys.RentalAgencyFeesNotNegative] = "Rental agency fees cannot be negative",
                [ValidationMessageKeys.MinRentRequired] = "Minimum rent is required for seasonal rental",
                [ValidationMessageKeys.MinRentGreaterThanZero] = "Minimum rent must be greater than 0",
                [ValidationMessageKeys.MaxRentRequired] = "Maximum rent is required for seasonal rental",
                [ValidationMessageKeys.MaxRentGreaterThanMinRent] = "Maximum rent must be greater than minimum rent",
                [ValidationMessageKeys.RentalTypeRequired] = "Rental type is required for rental",
                [ValidationMessageKeys.RentalDurationGreaterThanZero] = "Rental duration must be greater than 0",
                [ValidationMessageKeys.BeddingsCountNotNegative] = "Beddings count cannot be negative",
                [ValidationMessageKeys.MinOccupantsNotNegative] = "Minimum occupants cannot be negative",
                [ValidationMessageKeys.MaxOccupantsNotNegative] = "Maximum occupants cannot be negative",
                [ValidationMessageKeys.MaxOccupantsGreaterThanMinOccupants] = "Maximum occupants must be greater than minimum occupants",
                
                // Tenant fees
                [ValidationMessageKeys.TenantPercentageRentRange] = "Tenant rent percentage must be between 0 and 100",
                [ValidationMessageKeys.TenantSelectionFeesNotNegative] = "Tenant selection fees cannot be negative",
                [ValidationMessageKeys.LeaseWritingFeesNotNegative] = "Lease writing fees cannot be negative",
                [ValidationMessageKeys.FileFeesNotNegative] = "File constitution fees cannot be negative",
                [ValidationMessageKeys.InventoryFeesNotNegative] = "Inventory fees cannot be negative",
                [ValidationMessageKeys.OtherAgencyFeesNotNegative] = "Other agency fees cannot be negative",
                
                // Landlord fees
                [ValidationMessageKeys.LandlordPercentageRentRange] = "Landlord rent percentage must be between 0 and 100",
                [ValidationMessageKeys.LandlordSelectionFeesNotNegative] = "Landlord selection fees cannot be negative",
                [ValidationMessageKeys.LandlordLeaseWritingFeesNotNegative] = "Landlord lease writing fees cannot be negative",
                [ValidationMessageKeys.LandlordFileFeesNotNegative] = "Landlord file constitution fees cannot be negative",
                [ValidationMessageKeys.LandlordInventoryFeesNotNegative] = "Landlord inventory fees cannot be negative",
                [ValidationMessageKeys.LandlordOtherAgencyFeesNotNegative] = "Landlord other agency fees cannot be negative",
                [ValidationMessageKeys.LandlordTotalFeesNotNegative] = "Landlord total fees cannot be negative",

                // SALE SURFACES AND CHARACTERISTICS
                [ValidationMessageKeys.CadastralAreaNotNegative] = "Cadastral area cannot be negative",
                [ValidationMessageKeys.CadastralAreaSaleOnly] = "Cadastral area is available only for house sales",
                [ValidationMessageKeys.ConstructionTypeSaleOnly] = "Construction type is available only for sales",
                [ValidationMessageKeys.BuildingFloorsCountNotNegative] = "Building floors count cannot be negative",
                [ValidationMessageKeys.BuildingFloorsCountApartmentSaleOnly] = "Building floors count is available only for apartment sales",
                [ValidationMessageKeys.CommercialSaleFieldsOnly] = "These fields are available only for commercial sales",

                // LAND SALES
                [ValidationMessageKeys.TotalFloorAreaLandSaleOnly] = "Total floor area is available only for land sales",
                [ValidationMessageKeys.GroundFootprintAreaLandSaleOnly] = "Ground footprint area is available only for land sales",
                [ValidationMessageKeys.ZoneAAreaLandSaleOnly] = "Zone A area is available only for land sales",

                // DATES
                [ValidationMessageKeys.AvailableDateNotPast] = "Available date cannot be in the past",
                [ValidationMessageKeys.ListedDateNotFuture] = "Listed date cannot be in the future",
                [ValidationMessageKeys.SoldDateAfterListedDate] = "Sold date must be after listed date",
                [ValidationMessageKeys.MandateStartDateRequired] = "Mandate start date is required if mandate number is defined",
                [ValidationMessageKeys.MandateEndDateAfterStartDate] = "Mandate end date must be after start date",

                // MANDATE/PRIVATE DATA
                [ValidationMessageKeys.MandateNumberMaxLength] = "Mandate number cannot exceed 100 characters",
                [ValidationMessageKeys.KeyNumberMaxLength] = "Key number cannot exceed 100 characters",
                [ValidationMessageKeys.LandRegistryReferenceMaxLength] = "Land registry reference cannot exceed 100 characters",
                [ValidationMessageKeys.InternalCodeMaxLength] = "Internal code cannot exceed 100 characters",

                // ADDRESS
                [ValidationMessageKeys.AddressStreetRequired] = "Street is required",
                [ValidationMessageKeys.AddressStreetMaxLength] = "Street cannot exceed 255 characters",
                [ValidationMessageKeys.AddressPostalCodeRequired] = "Postal code is required",
                [ValidationMessageKeys.AddressPostalCodeFormat] = "Postal code must be in French format (5 digits)",
                [ValidationMessageKeys.AddressCityRequired] = "City is required",
                [ValidationMessageKeys.AddressCityMaxLength] = "City cannot exceed 100 characters",
                [ValidationMessageKeys.AddressCountryRequired] = "Country is required",
                [ValidationMessageKeys.AddressCountryMaxLength] = "Country cannot exceed 100 characters",

                // ROOM
                [ValidationMessageKeys.RoomNameRequired] = "Room name is required",
                [ValidationMessageKeys.RoomNameMaxLength] = "Room name cannot exceed 100 characters",
                [ValidationMessageKeys.RoomSurfaceGreaterThanZero] = "Room surface must be greater than 0",
                [ValidationMessageKeys.RoomDetailsRequired] = "At least one room is required for this property type",
            }
        }
    };

    public string GetMessage(string key, string? culture = null)
    {
        var lang = NormalizeCulture(culture ?? _culture);

        if (Translations.TryGetValue(lang, out var messages))
        {
            return messages.TryGetValue(key, out var message) 
                ? message 
                : $"[{key}]"; // Fallback au clé si traduction pas trouvée
        }

        // Fallback au français si langue pas trouvée
        return Translations["fr"].TryGetValue(key, out var frMessage) 
            ? frMessage 
            : $"[{key}]";
    }

    public void SetCulture(string culture)
    {
        _culture = NormalizeCulture(culture);
    }

    public string GetCulture() => _culture;

    /// <summary>
    /// Normalise la culture (ex: "fr-FR" → "fr", "en-US" → "en")
    /// </summary>
    private static string NormalizeCulture(string culture)
    {
        if (string.IsNullOrEmpty(culture))
            return "fr";

        var parts = culture.Split('-');
        var lang = parts[0].ToLowerInvariant();

        return lang switch
        {
            "fr" => "fr",
            "en" => "en",
            _ => "fr" // Défaut français
        };
    }
}
