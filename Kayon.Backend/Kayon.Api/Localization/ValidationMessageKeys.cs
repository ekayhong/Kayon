namespace Kayon.Api.Localization;

/// <summary>
/// Clés de traduction pour les messages de validation des propriétés
/// </summary>
public static class ValidationMessageKeys
{
    // ========== GLOBALES ==========
    public const string TitleRequired = "validation.property.title.required";
    public const string TitleMaxLength = "validation.property.title.max_length";
    public const string PropertyTypeInvalid = "validation.property.property_type.invalid";
    public const string TransactionTypeInvalid = "validation.property.transaction_type.invalid";
    public const string PropertyTypeReadOnlyOnEdit = "validation.property.property_type.read_only_on_edit";
    public const string TransactionTypeReadOnlyOnEdit = "validation.property.transaction_type.read_only_on_edit";
    public const string StatusInvalid = "validation.property.status.invalid";
    public const string NegotiatorUserIdRequired = "validation.property.negotiatorUserId.required";
    public const string AddressRequired = "validation.property.address.required";

    // ========== FINANCIÈRES ==========
    public const string NetSellerPriceGreaterThanZero = "validation.property.net_seller_price.greater_than_zero";
    public const string AgencyFeesIncludedPriceGreaterThanZero = "validation.property.agency_fees_included_price.greater_than_zero";
    public const string MonthlyRentGreaterThanZero = "validation.property.monthly_rent.greater_than_zero";
    public const string MonthlyChargesNotNegative = "validation.property.monthly_charges.not_negative";
    public const string PropertyTaxNotNegative = "validation.property.property_tax.not_negative";
    public const string HousingTaxNotNegative = "validation.property.housing_tax.not_negative";
    public const string AgencyCommissionNotNegative = "validation.property.agency_commission.not_negative";
    public const string AverageAnnualChargesNotNegative = "validation.property.average_annual_charges.not_negative";

    // ========== SURFACES ==========
    public const string LivingAreaGreaterThanZero = "validation.property.living_area.greater_than_zero";
    public const string LandAreaRequired = "validation.property.land_area.required";
    public const string GroundFootprintRequired = "validation.property.ground_footprint.required";
    public const string GroundFootprintNotNegative = "validation.property.ground_footprint.not_negative";
    public const string MaxHeightRequired = "validation.property.max_height.required";
    public const string MaxHeightNotNegative = "validation.property.max_height.not_negative";
    public const string SetbackDistanceRequired = "validation.property.setback_distance.required";
    public const string SetbackDistanceNotNegative = "validation.property.setback_distance.not_negative";
    public const string TotalAreaGreaterThanZero = "validation.property.total_area.greater_than_zero";
    public const string LivingRoomAreaGreaterThanZero = "validation.property.living_room_area.greater_than_zero";
    public const string TerraceAreaGreaterThanZero = "validation.property.terrace_area.greater_than_zero";
    public const string GardenAreaGreaterThanZero = "validation.property.garden_area.greater_than_zero";

    // ========== CARACTÉRISTIQUES TECHNIQUES ==========
    public const string RoomsCountMinimum = "validation.property.rooms_count.minimum";
    public const string RoomsCountNotApplicable = "validation.property.rooms_count.not_applicable";
    public const string BedroomsCountNotNegative = "validation.property.bedrooms_count.not_negative";
    public const string BedroomsCountExceedsRoomsCount = "validation.property.bedrooms_count.exceeds_rooms_count";
    public const string BathroomsCountNotNegative = "validation.property.bathrooms_count.not_negative";
    public const string ShowerRoomsCountNotNegative = "validation.property.shower_rooms_count.not_negative";
    public const string ToiletsCountNotNegative = "validation.property.toilets_count.not_negative";
    public const string FloorNotNegative = "validation.property.floor.not_negative";
    public const string FloorNotApplicable = "validation.property.floor.not_applicable";
    public const string ConstructionYearMinimum = "validation.property.construction_year.minimum";
    public const string ConstructionYearNotFuture = "validation.property.construction_year.not_future";
    public const string BalconiesCountNotNegative = "validation.property.balconies_count.not_negative";
    public const string TerraceCountNotNegative = "validation.property.terrace_count.not_negative";
    public const string CellarsCountNotNegative = "validation.property.cellars_count.not_negative";
    public const string ParkingsCountNotNegative = "validation.property.parkings_count.not_negative";
    public const string GaragesCountNotNegative = "validation.property.garages_count.not_negative";

    // ========== COPROPRIÉTÉ ==========
    public const string LotsCountGreaterThanZero = "validation.property.lots_count.greater_than_zero";
    public const string LotsCountNotApplicable = "validation.property.lots_count.not_applicable";
    public const string CoproAnnualChargesQuotaRequired = "validation.property.copro_annual_charges_quota.required";
    public const string CoproAnnualChargesQuotaNotNegative = "validation.property.copro_annual_charges_quota.not_negative";
    public const string CoproTotalLotsRequired = "validation.property.copro_total_lots.required";
    public const string CoproTotalLotsGreaterThanZero = "validation.property.copro_total_lots.greater_than_zero";
    public const string OngoingProceduresRequired = "validation.property.ongoing_procedures.required";

    // ========== VIAGER ==========

    // ========== TRANSACTION ==========
    public const string MonthlyRentRequired = "validation.property.monthly_rent.required";
    public const string NetSellerPriceRequired = "validation.property.net_seller_price.required";
    public const string EnergyLabelRequired = "validation.property.energy_label.required";
    public const string EnergyLabelRange = "validation.property.energy_label.range";
    public const string ClimateLabelRequired = "validation.property.climate_label.required";
    public const string ClimateLabelRange = "validation.property.climate_label.range";
    public const string EnergyCostMinMaxRequired = "validation.property.energy_cost_min_max.required";
    public const string EnergyCostMinMaxNotNegative = "validation.property.energy_cost_min_max.not_negative";
    public const string EnergyReferenceYearRequired = "validation.property.energy_reference_year.required";
    public const string EnergyReferenceYearRange = "validation.property.energy_reference_year.range";

    // ========== LOCATION SPÉCIFIQUE ==========
    public const string SecurityDepositNotNegative = "validation.property.security_deposit.not_negative";
    public const string RentalAgencyFeesNotNegative = "validation.property.rental_agency_fees.not_negative";
    public const string MinRentRequired = "validation.property.min_rent.required";
    public const string MinRentGreaterThanZero = "validation.property.min_rent.greater_than_zero";
    public const string MaxRentRequired = "validation.property.max_rent.required";
    public const string MaxRentGreaterThanMinRent = "validation.property.max_rent.greater_than_min_rent";
    public const string RentalTypeRequired = "validation.property.rental_type.required";
    public const string RentalDurationGreaterThanZero = "validation.property.rental_duration.greater_than_zero";
    public const string BeddingsCountNotNegative = "validation.property.beddings_count.not_negative";
    public const string MinOccupantsNotNegative = "validation.property.min_occupants.not_negative";
    public const string MaxOccupantsNotNegative = "validation.property.max_occupants.not_negative";
    public const string MaxOccupantsGreaterThanMinOccupants = "validation.property.max_occupants.greater_than_min_occupants";
    
    // Honoraires locataire
    public const string TenantPercentageRentRange = "validation.property.tenant_percentage_rent.range";
    public const string TenantSelectionFeesNotNegative = "validation.property.tenant_selection_fees.not_negative";
    public const string LeaseWritingFeesNotNegative = "validation.property.lease_writing_fees.not_negative";
    public const string FileFeesNotNegative = "validation.property.file_fees.not_negative";
    public const string InventoryFeesNotNegative = "validation.property.inventory_fees.not_negative";
    public const string OtherAgencyFeesNotNegative = "validation.property.other_agency_fees.not_negative";
    
    // Honoraires bailleur
    public const string LandlordPercentageRentRange = "validation.property.landlord_percentage_rent.range";
    public const string LandlordSelectionFeesNotNegative = "validation.property.landlord_selection_fees.not_negative";
    public const string LandlordLeaseWritingFeesNotNegative = "validation.property.landlord_lease_writing_fees.not_negative";
    public const string LandlordFileFeesNotNegative = "validation.property.landlord_file_fees.not_negative";
    public const string LandlordInventoryFeesNotNegative = "validation.property.landlord_inventory_fees.not_negative";
    public const string LandlordOtherAgencyFeesNotNegative = "validation.property.landlord_other_agency_fees.not_negative";
    public const string LandlordTotalFeesNotNegative = "validation.property.landlord_total_fees.not_negative";

    // ========== SURFACES ET CARACTÉRISTIQUES VENTE ==========
    public const string CadastralAreaNotNegative = "validation.property.cadastral_area.not_negative";
    public const string CadastralAreaSaleOnly = "validation.property.cadastral_area.sale_only";
    public const string ConstructionTypeSaleOnly = "validation.property.construction_type.sale_only";
    public const string BuildingFloorsCountNotNegative = "validation.property.building_floors_count.not_negative";
    public const string BuildingFloorsCountApartmentSaleOnly = "validation.property.building_floors_count.apartment_sale_only";
    public const string CommercialSaleFieldsOnly = "validation.property.commercial_sale_fields.only";
    public const string TotalFloorAreaLandSaleOnly = "validation.property.total_floor_area.land_sale_only";
    public const string GroundFootprintAreaLandSaleOnly = "validation.property.ground_footprint_area.land_sale_only";
    public const string ZoneAAreaLandSaleOnly = "validation.property.zone_a_area.land_sale_only";

    // ========== DATES ==========
    public const string AvailableDateNotPast = "validation.property.available_date.not_past";
    public const string ListedDateNotFuture = "validation.property.listed_date.not_future";
    public const string SoldDateAfterListedDate = "validation.property.sold_date.after_listed_date";
    public const string MandateStartDateRequired = "validation.property.mandate_start_date.required";
    public const string MandateEndDateAfterStartDate = "validation.property.mandate_end_date.after_start_date";

    // ========== DONNÉES MANDAT/PRIVÉES ==========
    public const string MandateNumberMaxLength = "validation.property.mandate_number.max_length";
    public const string KeyNumberMaxLength = "validation.property.key_number.max_length";
    public const string LandRegistryReferenceMaxLength = "validation.property.land_registry_reference.max_length";
    public const string InternalCodeMaxLength = "validation.property.internal_code.max_length";

    // ========== ADDRESS ==========
    public const string AddressStreetRequired = "validation.address.street.required";
    public const string AddressStreetMaxLength = "validation.address.street.max_length";
    public const string AddressPostalCodeRequired = "validation.address.postal_code.required";
    public const string AddressPostalCodeFormat = "validation.address.postal_code.format";
    public const string AddressCityRequired = "validation.address.city.required";
    public const string AddressCityMaxLength = "validation.address.city.max_length";
    public const string AddressCountryRequired = "validation.address.country.required";
    public const string AddressCountryMaxLength = "validation.address.country.max_length";

    // ========== ROOM ==========
    public const string RoomNameRequired = "validation.room.name.required";
    public const string RoomNameMaxLength = "validation.room.name.max_length";
    public const string RoomSurfaceGreaterThanZero = "validation.room.surface.greater_than_zero";
    public const string RoomDetailsRequired = "validation.room_details.required";
}
