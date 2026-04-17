import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/entities/property.dart';
import 'providers/property_providers.dart';
import '../../agency/presentation/providers/agency_context_provider.dart';
import '../../../shared/widgets/agency_warning_widget.dart';
import '../../../shared/widgets/property_reference_badge.dart';
import 'widgets/property_stepper_widget.dart';
import 'widgets/property_photos_widget.dart';
import 'providers/property_workflow_provider.dart';
import 'widgets/property_address_utils.dart';

class PropertyFormScreen extends ConsumerStatefulWidget {
  final Property? property; // null = création, non-null = édition

  const PropertyFormScreen({super.key, this.property});

  @override
  ConsumerState<PropertyFormScreen> createState() => _PropertyFormScreenState();
}

class _PropertyFormScreenState extends ConsumerState<PropertyFormScreen> {
  int _step = 0;
  final _formKeyQuick = GlobalKey<FormState>();
  final _formKeyStep1 = GlobalKey<FormState>();
  final _formKeyStep3 = GlobalKey<FormState>();
  final _photosWidgetKey = GlobalKey<PropertyPhotosWidgetState>();
  bool isSaving = false;
  String? errorMessage;

  // Form controllers - Step 1: Informations générales
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController agencyFeesIncludedPriceController =
      TextEditingController();
  final TextEditingController monthlyChargesController =
      TextEditingController();
  final TextEditingController propertyTaxController = TextEditingController();
  final TextEditingController housingTaxController = TextEditingController();
  final TextEditingController agencyCommissionController =
      TextEditingController();
  final TextEditingController securityDepositController =
      TextEditingController();
  final TextEditingController averageAnnualChargesController =
      TextEditingController();
  final TextEditingController chargeDetailsController = TextEditingController();
  final TextEditingController rentalAgencyFeesController =
      TextEditingController();
  final TextEditingController minRentController = TextEditingController();
  final TextEditingController maxRentController = TextEditingController();
  final TextEditingController rentalTypeController = TextEditingController();
  final TextEditingController rentalDurationController =
      TextEditingController();
  final TextEditingController hotWaterTypeController = TextEditingController();
  final TextEditingController beddingsCountController = TextEditingController();
  final TextEditingController minOccupantsController = TextEditingController();
  final TextEditingController maxOccupantsController = TextEditingController();
  final TextEditingController tenantPercentageRentController =
      TextEditingController();
  final TextEditingController tenantSelectionFeesController =
      TextEditingController();
  final TextEditingController leaseWritingFeesController =
      TextEditingController();
  final TextEditingController fileFeesController = TextEditingController();
  final TextEditingController inventoryFeesController = TextEditingController();
  final TextEditingController otherAgencyFeesController =
      TextEditingController();
  final TextEditingController landlordPercentageRentController =
      TextEditingController();
  final TextEditingController landlordSelectionFeesController =
      TextEditingController();
  final TextEditingController landlordLeaseWritingFeesController =
      TextEditingController();
  final TextEditingController landlordFileFeesController =
      TextEditingController();
  final TextEditingController landlordInventoryFeesController =
      TextEditingController();
  final TextEditingController landlordOtherAgencyFeesController =
      TextEditingController();
  final TextEditingController landlordTotalFeesController =
      TextEditingController();
  final TextEditingController authorizedActivityController =
      TextEditingController();
  final TextEditingController legalFormController = TextEditingController();
  final TextEditingController leaseTypeController = TextEditingController();
  final TextEditingController chargePeriodicityController =
      TextEditingController();
  final TextEditingController rentPeriodicityController =
      TextEditingController();
  final TextEditingController paymentFrequencyController =
      TextEditingController();
  final TextEditingController sectorController = TextEditingController();
  final TextEditingController publicTownController = TextEditingController();
  final TextEditingController publicPostalCodeController =
      TextEditingController();
  final TextEditingController propertyNatureController =
      TextEditingController();
  final TextEditingController availableDateController = TextEditingController();
  final TextEditingController reducedFeesDateController =
      TextEditingController();
  final TextEditingController listedDateController = TextEditingController();
  final TextEditingController soldDateController = TextEditingController();
  final TextEditingController mandateTypeController = TextEditingController();
  final TextEditingController mandateNumberController = TextEditingController();
  final TextEditingController mandateStartDateController =
      TextEditingController();
  final TextEditingController mandateEndDateController =
      TextEditingController();
  final TextEditingController internalCodeController = TextEditingController();
  final TextEditingController propertyCodeController = TextEditingController();
  final TextEditingController keyNumberController = TextEditingController();
  final TextEditingController landRegistryReferenceController =
      TextEditingController();
  final TextEditingController lotNumberController = TextEditingController();
  final TextEditingController privateCommentController =
      TextEditingController();
  final TextEditingController ownerController = TextEditingController();
  final TextEditingController ownerDisplayNameController =
      TextEditingController();
  final TextEditingController buyerContactController = TextEditingController();
  final TextEditingController negotiatorUserIdController =
      TextEditingController();
  final TextEditingController ownerContactIdController =
      TextEditingController();
  final TextEditingController notaryContactIdController =
      TextEditingController();
  final TextEditingController syndicContactIdController =
      TextEditingController();
  final TextEditingController salesOriginController = TextEditingController();
  final TextEditingController saleReasonController = TextEditingController();
  final TextEditingController usufructTypeController = TextEditingController();
  final TextEditingController usufructHolderBirthDateController =
      TextEditingController();
  final TextEditingController usufructEndDateController =
      TextEditingController();
  final TextEditingController usufructPercentageController =
      TextEditingController();
  final TextEditingController bareOwnershipPercentageController =
      TextEditingController();
  final TextEditingController fullOwnershipValueController =
      TextEditingController();
  final TextEditingController usufructValueController = TextEditingController();
  final TextEditingController bareOwnershipValueController =
      TextEditingController();
  final TextEditingController bouquetAmountController = TextEditingController();
  final TextEditingController monthlyAnnuityController =
      TextEditingController();
  final TextEditingController annuityIndexationRuleController =
      TextEditingController();
  final TextEditingController numberOfHeadsController = TextEditingController();
  final TextEditingController head1BirthDateController =
      TextEditingController();
  final TextEditingController head2BirthDateController =
      TextEditingController();
  final TextEditingController lifeAnnuityTypeController =
      TextEditingController();
  final TextEditingController annuityIndexReferenceController =
      TextEditingController();
  final TextEditingController annuityIndexPeriodicityController =
      TextEditingController();
  final TextEditingController reversibilityRateController =
      TextEditingController();
  final TextEditingController occupantChargesResponsibilityController =
      TextEditingController();
  final TextEditingController estimatedLifeExpectancyYearsController =
      TextEditingController();
  final TextEditingController referenceAgeController = TextEditingController();
  final TextEditingController demembrementTypeController =
      TextEditingController();
  final TextEditingController usufructDurationYearsController =
      TextEditingController();
  final TextEditingController plannedUsufructEndDateController =
      TextEditingController();
  final TextEditingController usufructBeneficiaryContactIdController =
      TextEditingController();
  final TextEditingController bareOwnershipBeneficiaryContactIdController =
      TextEditingController();
  final TextEditingController usufructShareController = TextEditingController();
  final TextEditingController bareOwnershipShareController =
      TextEditingController();
  final TextEditingController usufructRightTypeController =
      TextEditingController();

  // Selected values - Step 1
  PropertyType selectedPropertyType = PropertyType.apartment;
  TransactionType selectedTransactionType = TransactionType.sale;
  PropertyStatus selectedStatus = PropertyStatus.available;

  // Form controllers - Step 2: Caractéristiques
  final TextEditingController livingAreaController = TextEditingController();
  final TextEditingController landAreaController = TextEditingController();
  final TextEditingController roomsCountController = TextEditingController();
  final TextEditingController bedroomsCountController = TextEditingController();
  final TextEditingController bathroomsCountController =
      TextEditingController();
  final TextEditingController showerRoomsCountController =
      TextEditingController();
  final TextEditingController toiletsCountController = TextEditingController();
  final TextEditingController floorController = TextEditingController();
  final TextEditingController buildingFloorsCountController =
      TextEditingController();
  final TextEditingController constructionYearController =
      TextEditingController();
  final TextEditingController constructionTypeController =
      TextEditingController();
  final TextEditingController heatingTypeController = TextEditingController();
  final TextEditingController kitchenTypeController = TextEditingController();
  final TextEditingController livingRoomAreaController =
      TextEditingController();
  final TextEditingController terraceAreaController = TextEditingController();
  final TextEditingController gardenAreaController = TextEditingController();
  final TextEditingController cadastralAreaController = TextEditingController();
  final TextEditingController totalAreaController = TextEditingController();
  final TextEditingController totalFloorAreaController =
      TextEditingController();
  final TextEditingController groundFootprintAreaController =
      TextEditingController();
  final TextEditingController groundFootprintController =
      TextEditingController();
  final TextEditingController maxHeightController = TextEditingController();
  final TextEditingController setbackDistanceController =
      TextEditingController();
  final TextEditingController zoneAAreaController = TextEditingController();
  final TextEditingController floorAliasController = TextEditingController();
  final TextEditingController viewController = TextEditingController();
  final TextEditingController exposureController = TextEditingController();
  final TextEditingController generalConditionController =
      TextEditingController();
  final TextEditingController lotsCountController = TextEditingController();
  final TextEditingController coproAnnualChargesQuotaController =
      TextEditingController();
  final TextEditingController coproTotalLotsController =
      TextEditingController();
  final TextEditingController ongoingProceduresController =
      TextEditingController();
  final TextEditingController nominationTypeController =
      TextEditingController();
  final TextEditingController energyCostMinMaxController =
      TextEditingController();
  final TextEditingController energyReferenceYearController =
      TextEditingController();
  String? selectedOrientation;
  String? selectedEnergyLabel;
  String? selectedClimateLabel;
  bool isCoProperty = false;
  bool zoneTendue = false;
  bool interdictionLouer = false;
  bool isSignboardDisplayed = false;
  bool isWindowDisplayEnabled = false;
  bool propertyTaxChargedToTenant = false;
  bool autoCalculateTenantFees = false;
  bool percentageBasedCalculation = false;
  bool autoCalculateLandlordFees = false;
  bool landlordPercentageBasedCalculation = false;
  bool useAutomaticBareme = true;
  bool isAnnuityIndexed = false;
  bool isAnnuityReversible = false;
  bool? canRentProperty;
  bool hasBackupPlan = false;
  bool isCarrezLaw = false;

  // Form controllers - Step 3: Adresse
  final TextEditingController streetNumberController = TextEditingController();
  final TextEditingController streetController = TextEditingController();
  final TextEditingController postalCodeController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController districtController = TextEditingController();
  final TextEditingController countryController = TextEditingController(
    text: 'France',
  );

  // Step 4: Rooms
  late List<PropertyRoom> _roomDetails;

  // Step 5: Photos
  List<String> _photoUrls = [];

  @override
  void initState() {
    super.initState();
    // Initialiser la liste des pièces
    _roomDetails = [];
    // Si on est en mode édition, pré-remplir les champs
    if (widget.property != null) {
      _populateFields(widget.property!);
    }
  }

  void _populateFields(Property property) {
    titleController.text = property.title;
    descriptionController.text = property.description ?? '';

    // Prix selon le type de transaction
    if ((property.transactionType == TransactionType.sale ||
            property.transactionType == TransactionType.lifeAnnuity ||
            property.transactionType == TransactionType.bareOwnership ||
            property.transactionType == TransactionType.usufructSale) &&
        property.netSellerPrice != null) {
      priceController.text = property.netSellerPrice!.toStringAsFixed(0);
    } else if (property.transactionType == TransactionType.rental &&
        property.monthlyRent != null) {
      priceController.text = property.monthlyRent!.toStringAsFixed(0);
    }

    selectedPropertyType = property.propertyType;
    selectedTransactionType = property.transactionType;
    selectedStatus = property.status;
    zoneTendue = property.zoneTendue;
    interdictionLouer = property.interdictionLouer;

    if (property.agencyFeesIncludedPrice != null) {
      agencyFeesIncludedPriceController.text = property.agencyFeesIncludedPrice!
          .toStringAsFixed(0);
    }
    if (property.monthlyCharges != null) {
      monthlyChargesController.text = property.monthlyCharges!.toStringAsFixed(
        0,
      );
    }
    if (property.propertyTax != null) {
      propertyTaxController.text = property.propertyTax!.toStringAsFixed(0);
    }
    if (property.housingTax != null) {
      housingTaxController.text = property.housingTax!.toStringAsFixed(0);
    }
    if (property.agencyCommission != null) {
      agencyCommissionController.text = property.agencyCommission!
          .toStringAsFixed(0);
    }
    if (property.securityDeposit != null) {
      securityDepositController.text = property.securityDeposit!
          .toStringAsFixed(0);
    }
    if (property.averageAnnualCharges != null) {
      averageAnnualChargesController.text = property.averageAnnualCharges!
          .toStringAsFixed(0);
    }
    chargeDetailsController.text = property.chargeDetails ?? '';
    if (property.rentalAgencyFees != null) {
      rentalAgencyFeesController.text = property.rentalAgencyFees!
          .toStringAsFixed(0);
    }
    if (property.minRent != null) {
      minRentController.text = property.minRent!.toStringAsFixed(0);
    }
    if (property.maxRent != null) {
      maxRentController.text = property.maxRent!.toStringAsFixed(0);
    }
    rentalTypeController.text = property.rentalType ?? '';
    if (property.rentalDuration != null) {
      rentalDurationController.text = property.rentalDuration!.toString();
    }
    hotWaterTypeController.text = property.hotWaterType ?? '';
    if (property.beddingsCount != null) {
      beddingsCountController.text = property.beddingsCount!.toString();
    }
    if (property.minOccupants != null) {
      minOccupantsController.text = property.minOccupants!.toString();
    }
    if (property.maxOccupants != null) {
      maxOccupantsController.text = property.maxOccupants!.toString();
    }
    if (property.tenantPercentageRent != null) {
      tenantPercentageRentController.text = property.tenantPercentageRent!
          .toStringAsFixed(2);
    }
    if (property.tenantSelectionFees != null) {
      tenantSelectionFeesController.text = property.tenantSelectionFees!
          .toStringAsFixed(0);
    }
    if (property.leaseWritingFees != null) {
      leaseWritingFeesController.text = property.leaseWritingFees!
          .toStringAsFixed(0);
    }
    if (property.fileFees != null) {
      fileFeesController.text = property.fileFees!.toStringAsFixed(0);
    }
    if (property.inventoryFees != null) {
      inventoryFeesController.text = property.inventoryFees!.toStringAsFixed(0);
    }
    if (property.otherAgencyFees != null) {
      otherAgencyFeesController.text = property.otherAgencyFees!
          .toStringAsFixed(0);
    }
    if (property.landlordPercentageRent != null) {
      landlordPercentageRentController.text = property.landlordPercentageRent!
          .toStringAsFixed(2);
    }
    if (property.landlordSelectionFees != null) {
      landlordSelectionFeesController.text = property.landlordSelectionFees!
          .toStringAsFixed(0);
    }
    if (property.landlordLeaseWritingFees != null) {
      landlordLeaseWritingFeesController.text = property
          .landlordLeaseWritingFees!
          .toStringAsFixed(0);
    }
    if (property.landlordFileFees != null) {
      landlordFileFeesController.text = property.landlordFileFees!
          .toStringAsFixed(0);
    }
    if (property.landlordInventoryFees != null) {
      landlordInventoryFeesController.text = property.landlordInventoryFees!
          .toStringAsFixed(0);
    }
    if (property.landlordOtherAgencyFees != null) {
      landlordOtherAgencyFeesController.text = property.landlordOtherAgencyFees!
          .toStringAsFixed(0);
    }
    if (property.landlordTotalFees != null) {
      landlordTotalFeesController.text = property.landlordTotalFees!
          .toStringAsFixed(0);
    }
    autoCalculateTenantFees = property.autoCalculateTenantFees;
    percentageBasedCalculation = property.percentageBasedCalculation;
    autoCalculateLandlordFees = property.autoCalculateLandlordFees;
    landlordPercentageBasedCalculation =
        property.landlordPercentageBasedCalculation;
    authorizedActivityController.text = property.authorizedActivity ?? '';
    legalFormController.text = property.legalForm ?? '';
    leaseTypeController.text = property.leaseType ?? '';
    chargePeriodicityController.text = property.chargePeriodicity ?? '';
    rentPeriodicityController.text = property.rentPeriodicity ?? '';
    paymentFrequencyController.text = property.paymentFrequency ?? '';
    propertyTaxChargedToTenant = property.propertyTaxChargedToTenant ?? false;
    sectorController.text = property.sector ?? '';
    publicTownController.text = property.publicTown ?? '';
    publicPostalCodeController.text = property.publicPostalCode ?? '';
    propertyNatureController.text = property.propertyNature ?? '';
    availableDateController.text = _dateToInput(property.availableDate);
    reducedFeesDateController.text = _dateToInput(property.reducedFeesDate);
    listedDateController.text = _dateToInput(property.listedDate);
    soldDateController.text = _dateToInput(property.soldDate);
    mandateTypeController.text = property.mandateType ?? '';
    mandateNumberController.text = property.mandateNumber ?? '';
    mandateStartDateController.text = _dateToInput(property.mandateStartDate);
    mandateEndDateController.text = _dateToInput(property.mandateEndDate);
    internalCodeController.text = property.internalCode ?? '';
    propertyCodeController.text = property.propertyCode ?? '';
    keyNumberController.text = property.keyNumber ?? '';
    landRegistryReferenceController.text = property.landRegistryReference ?? '';
    lotNumberController.text = property.lotNumber ?? '';
    privateCommentController.text = property.privateComment ?? '';
    final ownerRaw = property.owner?.trim() ?? '';
    final ownerContactIdRaw = property.ownerContactId?.trim() ?? '';
    final ownerLooksLikeObjectId =
        ownerRaw.length == 24 &&
        RegExp(r'^[a-fA-F0-9]{24}$').hasMatch(ownerRaw);
    final normalizedOwnerContactId = ownerContactIdRaw.isNotEmpty
        ? ownerContactIdRaw
        : (ownerLooksLikeObjectId ? ownerRaw : '');
    ownerController.text = ownerRaw.isNotEmpty
        ? ownerRaw
        : normalizedOwnerContactId;
    ownerDisplayNameController.text = property.ownerDisplayName ?? '';
    buyerContactController.text = property.buyerContact ?? '';
    negotiatorUserIdController.text = property.negotiatorUserId;
    ownerContactIdController.text = normalizedOwnerContactId;
    notaryContactIdController.text = property.notaryContactId ?? '';
    syndicContactIdController.text = property.syndicContactId ?? '';
    salesOriginController.text = property.salesOrigin ?? '';
    saleReasonController.text = property.saleReason ?? '';
    isSignboardDisplayed = property.isSignboardDisplayed;
    isWindowDisplayEnabled = property.isWindowDisplayEnabled;

    final demembrement = property.demembrement;
    if (demembrement != null) {
      usufructTypeController.text = demembrement.usufructType;
      usufructHolderBirthDateController.text = _dateToInput(
        demembrement.usufructHolderBirthDate,
      );
      usufructEndDateController.text = _dateToInput(
        demembrement.usufructEndDate,
      );
      if (demembrement.usufructPercentage != null) {
        usufructPercentageController.text = demembrement.usufructPercentage!
            .toStringAsFixed(2);
      }
      if (demembrement.bareOwnershipPercentage != null) {
        bareOwnershipPercentageController.text = demembrement
            .bareOwnershipPercentage!
            .toStringAsFixed(2);
      }
      if (demembrement.fullOwnershipValue != null) {
        fullOwnershipValueController.text = demembrement.fullOwnershipValue!
            .toStringAsFixed(0);
      }
      if (demembrement.usufructValue != null) {
        usufructValueController.text = demembrement.usufructValue!
            .toStringAsFixed(0);
      }
      if (demembrement.bareOwnershipValue != null) {
        bareOwnershipValueController.text = demembrement.bareOwnershipValue!
            .toStringAsFixed(0);
      }
      if (demembrement.bouquetAmount != null) {
        bouquetAmountController.text = demembrement.bouquetAmount!
            .toStringAsFixed(0);
      }
      if (demembrement.monthlyAnnuity != null) {
        monthlyAnnuityController.text = demembrement.monthlyAnnuity!
            .toStringAsFixed(0);
      }
      annuityIndexationRuleController.text =
          demembrement.annuityIndexationRule ?? '';
      if (demembrement.numberOfHeads != null) {
        numberOfHeadsController.text = demembrement.numberOfHeads!.toString();
      }
      head1BirthDateController.text = _dateToInput(demembrement.head1BirthDate);
      head2BirthDateController.text = _dateToInput(demembrement.head2BirthDate);
      lifeAnnuityTypeController.text = demembrement.lifeAnnuityType ?? '';
      annuityIndexReferenceController.text =
          demembrement.annuityIndexReference ?? '';
      annuityIndexPeriodicityController.text =
          demembrement.annuityIndexPeriodicity ?? '';
      if (demembrement.reversibilityRate != null) {
        reversibilityRateController.text = demembrement.reversibilityRate!
            .toStringAsFixed(2);
      }
      occupantChargesResponsibilityController.text =
          demembrement.occupantChargesResponsibility ?? '';
      if (demembrement.estimatedLifeExpectancyYears != null) {
        estimatedLifeExpectancyYearsController.text = demembrement
            .estimatedLifeExpectancyYears!
            .toStringAsFixed(1);
      }
      if (demembrement.referenceAge != null) {
        referenceAgeController.text = demembrement.referenceAge!.toString();
      }
      demembrementTypeController.text = demembrement.demembrementType ?? '';
      if (demembrement.usufructDurationYears != null) {
        usufructDurationYearsController.text = demembrement
            .usufructDurationYears!
            .toString();
      }
      plannedUsufructEndDateController.text = _dateToInput(
        demembrement.plannedUsufructEndDate,
      );
      usufructBeneficiaryContactIdController.text =
          demembrement.usufructBeneficiaryContactId ?? '';
      bareOwnershipBeneficiaryContactIdController.text =
          demembrement.bareOwnershipBeneficiaryContactId ?? '';
      if (demembrement.usufructShare != null) {
        usufructShareController.text = demembrement.usufructShare!
            .toStringAsFixed(2);
      }
      if (demembrement.bareOwnershipShare != null) {
        bareOwnershipShareController.text = demembrement.bareOwnershipShare!
            .toStringAsFixed(2);
      }
      usufructRightTypeController.text = demembrement.usufructRightType ?? '';
      useAutomaticBareme = demembrement.useAutomaticBareme;
      isAnnuityIndexed = demembrement.isAnnuityIndexed;
      isAnnuityReversible = demembrement.isAnnuityReversible;
      canRentProperty = demembrement.canRentProperty;
    }

    // Caractéristiques
    if (property.livingArea != null) {
      livingAreaController.text = property.livingArea!.toStringAsFixed(0);
    }
    if (property.landArea != null) {
      landAreaController.text = property.landArea!.toStringAsFixed(0);
    }
    if (property.roomsCount != null) {
      roomsCountController.text = property.roomsCount!.toString();
    }
    if (property.bedroomsCount != null) {
      bedroomsCountController.text = property.bedroomsCount!.toString();
    }
    if (property.floor != null) {
      floorController.text = property.floor!.toString();
    }
    if (property.bathroomsCount != null) {
      bathroomsCountController.text = property.bathroomsCount!.toString();
    }
    if (property.showerRoomsCount != null) {
      showerRoomsCountController.text = property.showerRoomsCount!.toString();
    }
    if (property.toiletsCount != null) {
      toiletsCountController.text = property.toiletsCount!.toString();
    }
    if (property.buildingFloorsCount != null) {
      buildingFloorsCountController.text = property.buildingFloorsCount!
          .toString();
    }
    if (property.constructionYear != null) {
      constructionYearController.text = property.constructionYear!.toString();
    }
    if (property.constructionType != null) {
      constructionTypeController.text = property.constructionType!;
    }
    heatingTypeController.text = property.heatingType ?? '';
    kitchenTypeController.text = property.kitchenType ?? '';
    if (property.livingRoomArea != null) {
      livingRoomAreaController.text = property.livingRoomArea!.toStringAsFixed(
        0,
      );
    }
    if (property.terraceArea != null) {
      terraceAreaController.text = property.terraceArea!.toStringAsFixed(0);
    }
    if (property.gardenArea != null) {
      gardenAreaController.text = property.gardenArea!.toStringAsFixed(0);
    }
    if (property.cadastralArea != null) {
      cadastralAreaController.text = property.cadastralArea!.toStringAsFixed(0);
    }
    if (property.totalArea != null) {
      totalAreaController.text = property.totalArea!.toStringAsFixed(0);
    }
    if (property.totalFloorArea != null) {
      totalFloorAreaController.text = property.totalFloorArea!.toStringAsFixed(
        0,
      );
    }
    if (property.groundFootprintArea != null) {
      groundFootprintAreaController.text = property.groundFootprintArea!
          .toStringAsFixed(0);
    }
    if (property.groundFootprint != null) {
      groundFootprintController.text = property.groundFootprint!
          .toStringAsFixed(0);
    }
    if (property.maxHeight != null) {
      maxHeightController.text = property.maxHeight!.toStringAsFixed(0);
    }
    if (property.setbackDistance != null) {
      setbackDistanceController.text = property.setbackDistance!
          .toStringAsFixed(0);
    }
    if (property.zoneAArea != null) {
      zoneAAreaController.text = property.zoneAArea!.toStringAsFixed(0);
    }
    floorAliasController.text = property.floorAlias ?? '';
    viewController.text = property.view ?? '';
    exposureController.text = property.exposure ?? '';
    generalConditionController.text = property.generalCondition ?? '';

    isCoProperty = property.isCoProperty;
    if (property.lotsCount != null) {
      lotsCountController.text = property.lotsCount!.toString();
    }
    if (property.coproAnnualChargesQuota != null) {
      coproAnnualChargesQuotaController.text = property.coproAnnualChargesQuota!
          .toStringAsFixed(0);
    }
    if (property.coproTotalLots != null) {
      coproTotalLotsController.text = property.coproTotalLots!.toString();
    }
    if (property.ongoingProcedures != null) {
      ongoingProceduresController.text = property.ongoingProcedures!;
    }
    nominationTypeController.text = property.nominationType ?? '';
    hasBackupPlan = property.hasBackupPlan;
    isCarrezLaw = property.isCarrezLaw;

    selectedEnergyLabel = property.energyLabel.isEmpty
        ? null
        : property.energyLabel;
    selectedClimateLabel = property.climateLabel.isEmpty
        ? null
        : property.climateLabel;
    if (property.energyCostMinMax != null) {
      energyCostMinMaxController.text = property.energyCostMinMax!
          .toStringAsFixed(0);
    }
    if (property.energyReferenceYear != null) {
      energyReferenceYearController.text = property.energyReferenceYear!
          .toString();
    }
    selectedOrientation = property.orientation;

    // Adresse
    final streetParts = splitStreetAddress(property.address.street);
    streetNumberController.text = streetParts.streetNumber;
    streetController.text = streetParts.street;
    postalCodeController.text = property.address.postalCode ?? '';
    cityController.text = property.address.city ?? '';
    districtController.text = property.address.district ?? '';
    countryController.text = property.address.country ?? 'France';

    // Pièces
    _roomDetails = List.from(property.roomDetails);

    // Photos - extraire URLs depuis medias
    _photoUrls = property.medias.map((m) => m.url).toList();
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    agencyFeesIncludedPriceController.dispose();
    monthlyChargesController.dispose();
    propertyTaxController.dispose();
    housingTaxController.dispose();
    agencyCommissionController.dispose();
    securityDepositController.dispose();
    averageAnnualChargesController.dispose();
    chargeDetailsController.dispose();
    rentalAgencyFeesController.dispose();
    minRentController.dispose();
    maxRentController.dispose();
    rentalTypeController.dispose();
    rentalDurationController.dispose();
    hotWaterTypeController.dispose();
    beddingsCountController.dispose();
    minOccupantsController.dispose();
    maxOccupantsController.dispose();
    tenantPercentageRentController.dispose();
    tenantSelectionFeesController.dispose();
    leaseWritingFeesController.dispose();
    fileFeesController.dispose();
    inventoryFeesController.dispose();
    otherAgencyFeesController.dispose();
    landlordPercentageRentController.dispose();
    landlordSelectionFeesController.dispose();
    landlordLeaseWritingFeesController.dispose();
    landlordFileFeesController.dispose();
    landlordInventoryFeesController.dispose();
    landlordOtherAgencyFeesController.dispose();
    landlordTotalFeesController.dispose();
    authorizedActivityController.dispose();
    legalFormController.dispose();
    leaseTypeController.dispose();
    chargePeriodicityController.dispose();
    rentPeriodicityController.dispose();
    paymentFrequencyController.dispose();
    sectorController.dispose();
    publicTownController.dispose();
    publicPostalCodeController.dispose();
    propertyNatureController.dispose();
    availableDateController.dispose();
    reducedFeesDateController.dispose();
    listedDateController.dispose();
    soldDateController.dispose();
    mandateTypeController.dispose();
    mandateNumberController.dispose();
    mandateStartDateController.dispose();
    mandateEndDateController.dispose();
    internalCodeController.dispose();
    propertyCodeController.dispose();
    keyNumberController.dispose();
    landRegistryReferenceController.dispose();
    lotNumberController.dispose();
    privateCommentController.dispose();
    ownerController.dispose();
    ownerDisplayNameController.dispose();
    buyerContactController.dispose();
    negotiatorUserIdController.dispose();
    ownerContactIdController.dispose();
    notaryContactIdController.dispose();
    syndicContactIdController.dispose();
    salesOriginController.dispose();
    saleReasonController.dispose();
    usufructTypeController.dispose();
    usufructHolderBirthDateController.dispose();
    usufructEndDateController.dispose();
    usufructPercentageController.dispose();
    bareOwnershipPercentageController.dispose();
    fullOwnershipValueController.dispose();
    usufructValueController.dispose();
    bareOwnershipValueController.dispose();
    bouquetAmountController.dispose();
    monthlyAnnuityController.dispose();
    annuityIndexationRuleController.dispose();
    numberOfHeadsController.dispose();
    head1BirthDateController.dispose();
    head2BirthDateController.dispose();
    lifeAnnuityTypeController.dispose();
    annuityIndexReferenceController.dispose();
    annuityIndexPeriodicityController.dispose();
    reversibilityRateController.dispose();
    occupantChargesResponsibilityController.dispose();
    estimatedLifeExpectancyYearsController.dispose();
    referenceAgeController.dispose();
    demembrementTypeController.dispose();
    usufructDurationYearsController.dispose();
    plannedUsufructEndDateController.dispose();
    usufructBeneficiaryContactIdController.dispose();
    bareOwnershipBeneficiaryContactIdController.dispose();
    usufructShareController.dispose();
    bareOwnershipShareController.dispose();
    usufructRightTypeController.dispose();
    livingAreaController.dispose();
    landAreaController.dispose();
    roomsCountController.dispose();
    bedroomsCountController.dispose();
    bathroomsCountController.dispose();
    showerRoomsCountController.dispose();
    toiletsCountController.dispose();
    floorController.dispose();
    buildingFloorsCountController.dispose();
    constructionYearController.dispose();
    constructionTypeController.dispose();
    heatingTypeController.dispose();
    kitchenTypeController.dispose();
    livingRoomAreaController.dispose();
    terraceAreaController.dispose();
    gardenAreaController.dispose();
    cadastralAreaController.dispose();
    totalAreaController.dispose();
    totalFloorAreaController.dispose();
    groundFootprintAreaController.dispose();
    groundFootprintController.dispose();
    maxHeightController.dispose();
    setbackDistanceController.dispose();
    zoneAAreaController.dispose();
    floorAliasController.dispose();
    viewController.dispose();
    exposureController.dispose();
    generalConditionController.dispose();
    lotsCountController.dispose();
    coproAnnualChargesQuotaController.dispose();
    coproTotalLotsController.dispose();
    ongoingProceduresController.dispose();
    nominationTypeController.dispose();
    energyCostMinMaxController.dispose();
    energyReferenceYearController.dispose();
    streetNumberController.dispose();
    streetController.dispose();
    postalCodeController.dispose();
    cityController.dispose();
    districtController.dispose();
    countryController.dispose();
    super.dispose();
  }

  void _nextStep(List<PropertyFormStepId> visibleSteps) {
    if (_step >= 0 && _step < visibleSteps.length) {
      final currentStepId = visibleSteps[_step];
      if (currentStepId == PropertyFormStepId.quickIntake) {
        final isValid = _formKeyQuick.currentState?.validate() ?? false;
        if (!isValid) {
          return;
        }
      }

      if (currentStepId == PropertyFormStepId.general) {
        final isValid = _formKeyStep1.currentState?.validate() ?? false;
        if (!isValid) {
          return;
        }
      }
    }

    if (_step < visibleSteps.length - 1) {
      setState(() => _step++);
    }
  }

  void _prevStep() {
    if (_step > 0) setState(() => _step--);
  }

  Future<void> _saveProperty() async {
    if (titleController.text.trim().isEmpty ||
        priceController.text.trim().isEmpty) {
      setState(() => _step = 0);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Renseignez au minimum le titre et le prix.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Valider le step 3 (adresse)
    if (!_formKeyStep3.currentState!.validate()) return;

    // Vérifier qu'une agence est sélectionnée
    var currentAgencyId = ref.read(currentAgencyProvider);

    // Fallback: auto-select if only one agency and provider not yet resolved
    if (currentAgencyId == null && widget.property == null) {
      final agenciesAsync = ref.read(userAgenciesProvider);
      final agencies = agenciesAsync.asData?.value;
      if (agencies != null && agencies.length == 1) {
        currentAgencyId = agencies.first.id;
        ref.read(currentAgencyProvider.notifier).selectAgency(currentAgencyId);
      }
    }

    if (currentAgencyId == null && widget.property == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Veuillez sélectionner une agence avant de créer un bien',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
      errorMessage = null;
    });

    try {
      final property = Property(
        id: widget.property?.id ?? '',
        propertyType: selectedPropertyType,
        transactionType: selectedTransactionType,
        status: selectedStatus,
        title: titleController.text,
        description: descriptionController.text.isEmpty
            ? null
            : descriptionController.text,
        netSellerPrice:
            (selectedTransactionType == TransactionType.sale ||
                    selectedTransactionType == TransactionType.lifeAnnuity ||
                    selectedTransactionType == TransactionType.bareOwnership ||
                    selectedTransactionType == TransactionType.usufructSale) &&
                priceController.text.isNotEmpty
            ? _parseNumber(priceController.text)
            : null,
        monthlyRent:
            selectedTransactionType == TransactionType.rental &&
                priceController.text.isNotEmpty
            ? _parseNumber(priceController.text)
            : null,
        agencyFeesIncludedPrice:
            agencyFeesIncludedPriceController.text.isNotEmpty
            ? _parseNumber(agencyFeesIncludedPriceController.text)
            : null,
        monthlyCharges: monthlyChargesController.text.isNotEmpty
            ? _parseNumber(monthlyChargesController.text)
            : null,
        propertyTax: propertyTaxController.text.isNotEmpty
            ? _parseNumber(propertyTaxController.text)
            : null,
        housingTax: housingTaxController.text.isNotEmpty
            ? _parseNumber(housingTaxController.text)
            : null,
        agencyCommission: agencyCommissionController.text.isNotEmpty
            ? _parseNumber(agencyCommissionController.text)
            : null,
        securityDeposit: securityDepositController.text.isNotEmpty
            ? _parseNumber(securityDepositController.text)
            : null,
        averageAnnualCharges: averageAnnualChargesController.text.isNotEmpty
            ? _parseNumber(averageAnnualChargesController.text)
            : null,
        zoneTendue: zoneTendue,
        interdictionLouer: interdictionLouer,
        chargeDetails: chargeDetailsController.text.isNotEmpty
            ? chargeDetailsController.text
            : null,
        rentalAgencyFees: rentalAgencyFeesController.text.isNotEmpty
            ? _parseNumber(rentalAgencyFeesController.text)
            : null,
        minRent: minRentController.text.isNotEmpty
            ? _parseNumber(minRentController.text)
            : null,
        maxRent: maxRentController.text.isNotEmpty
            ? _parseNumber(maxRentController.text)
            : null,
        rentalType: rentalTypeController.text.isNotEmpty
            ? rentalTypeController.text
            : null,
        rentalDuration: rentalDurationController.text.isNotEmpty
            ? int.tryParse(rentalDurationController.text)
            : null,
        hotWaterType: hotWaterTypeController.text.isNotEmpty
            ? hotWaterTypeController.text
            : null,
        beddingsCount: beddingsCountController.text.isNotEmpty
            ? int.tryParse(beddingsCountController.text)
            : null,
        minOccupants: minOccupantsController.text.isNotEmpty
            ? int.tryParse(minOccupantsController.text)
            : null,
        maxOccupants: maxOccupantsController.text.isNotEmpty
            ? int.tryParse(maxOccupantsController.text)
            : null,
        tenantPercentageRent: tenantPercentageRentController.text.isNotEmpty
            ? _parseNumber(tenantPercentageRentController.text)
            : null,
        tenantSelectionFees: tenantSelectionFeesController.text.isNotEmpty
            ? _parseNumber(tenantSelectionFeesController.text)
            : null,
        leaseWritingFees: leaseWritingFeesController.text.isNotEmpty
            ? _parseNumber(leaseWritingFeesController.text)
            : null,
        fileFees: fileFeesController.text.isNotEmpty
            ? _parseNumber(fileFeesController.text)
            : null,
        inventoryFees: inventoryFeesController.text.isNotEmpty
            ? _parseNumber(inventoryFeesController.text)
            : null,
        otherAgencyFees: otherAgencyFeesController.text.isNotEmpty
            ? _parseNumber(otherAgencyFeesController.text)
            : null,
        autoCalculateTenantFees: autoCalculateTenantFees,
        percentageBasedCalculation: percentageBasedCalculation,
        landlordPercentageRent: landlordPercentageRentController.text.isNotEmpty
            ? _parseNumber(landlordPercentageRentController.text)
            : null,
        landlordSelectionFees: landlordSelectionFeesController.text.isNotEmpty
            ? _parseNumber(landlordSelectionFeesController.text)
            : null,
        landlordLeaseWritingFees:
            landlordLeaseWritingFeesController.text.isNotEmpty
            ? _parseNumber(landlordLeaseWritingFeesController.text)
            : null,
        landlordFileFees: landlordFileFeesController.text.isNotEmpty
            ? _parseNumber(landlordFileFeesController.text)
            : null,
        landlordInventoryFees: landlordInventoryFeesController.text.isNotEmpty
            ? _parseNumber(landlordInventoryFeesController.text)
            : null,
        landlordOtherAgencyFees:
            landlordOtherAgencyFeesController.text.isNotEmpty
            ? _parseNumber(landlordOtherAgencyFeesController.text)
            : null,
        landlordTotalFees: landlordTotalFeesController.text.isNotEmpty
            ? _parseNumber(landlordTotalFeesController.text)
            : null,
        autoCalculateLandlordFees: autoCalculateLandlordFees,
        landlordPercentageBasedCalculation: landlordPercentageBasedCalculation,
        livingArea: livingAreaController.text.isNotEmpty
            ? double.tryParse(livingAreaController.text)
            : null,
        landArea: landAreaController.text.isNotEmpty
            ? double.tryParse(landAreaController.text)
            : null,
        roomsCount: roomsCountController.text.isNotEmpty
            ? int.tryParse(roomsCountController.text)
            : null,
        bedroomsCount: bedroomsCountController.text.isNotEmpty
            ? int.tryParse(bedroomsCountController.text)
            : null,
        bathroomsCount: bathroomsCountController.text.isNotEmpty
            ? int.tryParse(bathroomsCountController.text)
            : null,
        showerRoomsCount: showerRoomsCountController.text.isNotEmpty
            ? int.tryParse(showerRoomsCountController.text)
            : null,
        toiletsCount: toiletsCountController.text.isNotEmpty
            ? int.tryParse(toiletsCountController.text)
            : null,
        orientation: selectedOrientation,
        floor: floorController.text.isNotEmpty
            ? int.tryParse(floorController.text)
            : null,
        buildingFloorsCount: buildingFloorsCountController.text.isNotEmpty
            ? int.tryParse(buildingFloorsCountController.text)
            : null,
        constructionYear: constructionYearController.text.isNotEmpty
            ? int.tryParse(constructionYearController.text)
            : null,
        constructionType: constructionTypeController.text.isNotEmpty
            ? constructionTypeController.text
            : null,
        heatingType: heatingTypeController.text.isNotEmpty
            ? heatingTypeController.text
            : null,
        kitchenType: kitchenTypeController.text.isNotEmpty
            ? kitchenTypeController.text
            : null,
        livingRoomArea: livingRoomAreaController.text.isNotEmpty
            ? _parseNumber(livingRoomAreaController.text)
            : null,
        terraceArea: terraceAreaController.text.isNotEmpty
            ? _parseNumber(terraceAreaController.text)
            : null,
        gardenArea: gardenAreaController.text.isNotEmpty
            ? _parseNumber(gardenAreaController.text)
            : null,
        cadastralArea: cadastralAreaController.text.isNotEmpty
            ? _parseNumber(cadastralAreaController.text)
            : null,
        totalArea: totalAreaController.text.isNotEmpty
            ? _parseNumber(totalAreaController.text)
            : null,
        totalFloorArea: totalFloorAreaController.text.isNotEmpty
            ? _parseNumber(totalFloorAreaController.text)
            : null,
        groundFootprintArea: groundFootprintAreaController.text.isNotEmpty
            ? _parseNumber(groundFootprintAreaController.text)
            : null,
        groundFootprint: groundFootprintController.text.isNotEmpty
            ? _parseNumber(groundFootprintController.text)
            : null,
        maxHeight: maxHeightController.text.isNotEmpty
            ? _parseNumber(maxHeightController.text)
            : null,
        setbackDistance: setbackDistanceController.text.isNotEmpty
            ? _parseNumber(setbackDistanceController.text)
            : null,
        zoneAArea: zoneAAreaController.text.isNotEmpty
            ? _parseNumber(zoneAAreaController.text)
            : null,
        floorAlias: floorAliasController.text.isNotEmpty
            ? floorAliasController.text
            : null,
        view: viewController.text.isNotEmpty ? viewController.text : null,
        exposure: exposureController.text.isNotEmpty
            ? exposureController.text
            : null,
        generalCondition: generalConditionController.text.isNotEmpty
            ? generalConditionController.text
            : null,
        isCoProperty: isCoProperty,
        lotsCount: lotsCountController.text.isNotEmpty
            ? int.tryParse(lotsCountController.text)
            : null,
        coproAnnualChargesQuota:
            coproAnnualChargesQuotaController.text.isNotEmpty
            ? _parseNumber(coproAnnualChargesQuotaController.text)
            : null,
        coproTotalLots: coproTotalLotsController.text.isNotEmpty
            ? int.tryParse(coproTotalLotsController.text)
            : null,
        ongoingProcedures: ongoingProceduresController.text.isNotEmpty
            ? ongoingProceduresController.text
            : null,
        nominationType: nominationTypeController.text.isNotEmpty
            ? nominationTypeController.text
            : null,
        hasBackupPlan: hasBackupPlan,
        isCarrezLaw: isCarrezLaw,
        energyLabel: selectedEnergyLabel ?? '',
        climateLabel: selectedClimateLabel ?? '',
        energyCostMinMax: energyCostMinMaxController.text.isNotEmpty
            ? _parseNumber(energyCostMinMaxController.text)
            : null,
        energyReferenceYear: energyReferenceYearController.text.isNotEmpty
            ? int.tryParse(energyReferenceYearController.text)
            : null,
        authorizedActivity: authorizedActivityController.text.isNotEmpty
            ? authorizedActivityController.text
            : null,
        legalForm: legalFormController.text.isNotEmpty
            ? legalFormController.text
            : null,
        leaseType: leaseTypeController.text.isNotEmpty
            ? leaseTypeController.text
            : null,
        chargePeriodicity: chargePeriodicityController.text.isNotEmpty
            ? chargePeriodicityController.text
            : null,
        rentPeriodicity: rentPeriodicityController.text.isNotEmpty
            ? rentPeriodicityController.text
            : null,
        paymentFrequency: paymentFrequencyController.text.isNotEmpty
            ? paymentFrequencyController.text
            : null,
        propertyTaxChargedToTenant: propertyTaxChargedToTenant,
        sector: sectorController.text.isNotEmpty ? sectorController.text : null,
        publicTown: publicTownController.text.isNotEmpty
            ? publicTownController.text
            : null,
        publicPostalCode: publicPostalCodeController.text.isNotEmpty
            ? publicPostalCodeController.text
            : null,
        propertyNature: propertyNatureController.text.isNotEmpty
            ? propertyNatureController.text
            : null,
        availableDate: _parseDate(availableDateController.text),
        reducedFeesDate: _parseDate(reducedFeesDateController.text),
        listedDate: _parseDate(listedDateController.text),
        soldDate: _parseDate(soldDateController.text),
        mandateType: mandateTypeController.text.isNotEmpty
            ? mandateTypeController.text
            : null,
        mandateNumber: mandateNumberController.text.isNotEmpty
            ? mandateNumberController.text
            : null,
        mandateStartDate: _parseDate(mandateStartDateController.text),
        mandateEndDate: _parseDate(mandateEndDateController.text),
        internalCode: internalCodeController.text.isNotEmpty
            ? internalCodeController.text
            : null,
        propertyCode: propertyCodeController.text.isNotEmpty
            ? propertyCodeController.text
            : null,
        keyNumber: keyNumberController.text.isNotEmpty
            ? keyNumberController.text
            : null,
        landRegistryReference: landRegistryReferenceController.text.isNotEmpty
            ? landRegistryReferenceController.text
            : null,
        lotNumber: lotNumberController.text.isNotEmpty
            ? lotNumberController.text
            : null,
        privateComment: privateCommentController.text.isNotEmpty
            ? privateCommentController.text
            : null,
        isSignboardDisplayed: isSignboardDisplayed,
        isWindowDisplayEnabled: isWindowDisplayEnabled,
        owner: ownerController.text.isNotEmpty ? ownerController.text : null,
        ownerDisplayName: ownerDisplayNameController.text.isNotEmpty
            ? ownerDisplayNameController.text
            : widget.property?.ownerDisplayName,
        buyerContact: buyerContactController.text.isNotEmpty
            ? buyerContactController.text
            : null,
        ownerContactId: ownerContactIdController.text.isNotEmpty
            ? ownerContactIdController.text
            : null,
        notaryContactId: notaryContactIdController.text.isNotEmpty
            ? notaryContactIdController.text
            : null,
        syndicContactId: syndicContactIdController.text.isNotEmpty
            ? syndicContactIdController.text
            : null,
        salesOrigin: salesOriginController.text.isNotEmpty
            ? salesOriginController.text
            : null,
        saleReason: saleReasonController.text.isNotEmpty
            ? saleReasonController.text
            : null,
        demembrement: _buildDemembrementDetails(),
        address: PropertyAddress(
          street: composeStreetAddress(
            streetNumber: streetNumberController.text,
            street: streetController.text,
          ),
          postalCode: postalCodeController.text.isEmpty
              ? null
              : postalCodeController.text,
          city: cityController.text.isEmpty ? null : cityController.text,
          district: districtController.text.isEmpty
              ? null
              : districtController.text,
          country: countryController.text.isEmpty
              ? null
              : countryController.text,
        ),
        negotiatorUserId: negotiatorUserIdController.text.trim().isNotEmpty
            ? negotiatorUserIdController.text.trim()
            : (widget.property?.negotiatorUserId ?? ''),
        agencyId: widget.property?.agencyId ?? currentAgencyId!,
        medias: widget.property?.medias ?? [],
        roomDetails: _roomDetails,
        createdAt: widget.property?.createdAt ?? DateTime.now(),
      );

      Property? savedProperty;
      final hadPendingPhotos =
          _photosWidgetKey.currentState?.hasPendingPhotos ?? false;

      if (widget.property != null) {
        // Mode édition
        final updateProperty = ref.read(updatePropertyUseCaseProvider);
        savedProperty = await updateProperty(property.id, property);

        // Uploader les photos en attente s'il y en a
        if (hadPendingPhotos) {
          await _photosWidgetKey.currentState?.uploadPendingPhotos();
        }
      } else {
        // Mode création
        final createProperty = ref.read(createPropertyUseCaseProvider);
        savedProperty = await createProperty(property);

        // Uploader les photos en attente avec le nouvel ID
        if (hadPendingPhotos) {
          final mediaDataSource = ref.read(mediaRemoteDatasourceProvider);
          final pendingPhotos = _photosWidgetKey.currentState!.pendingPhotos;
          final createdId = savedProperty.id.trim();

          if (createdId.isEmpty) {
            debugPrint('⚠️ Upload photos ignoré: ID bien créé vide');
          } else {
            try {
              // Upload des photos avec le propertyId fraîchement créé
              final uploadedMedias = await mediaDataSource
                  .uploadMultiplePlatformMedia(
                    propertyId: createdId,
                    files: pendingPhotos,
                  );

              debugPrint(
                '✅ ${uploadedMedias.length} photos uploadées après création',
              );
            } catch (e) {
              debugPrint('⚠️ Erreur upload photos après création: $e');
              // Ne pas bloquer la création si l'upload échoue
              // L'utilisateur pourra ajouter les photos en éditant la propriété
            }
          }
        }
      }

      // Invalider les providers pour rafraîchir les listes
      ref.invalidate(allPropertiesProvider);
      ref.invalidate(salePropertiesProvider);
      ref.invalidate(rentalPropertiesProvider);
      ref.invalidate(saleAndLifeAnnuityPropertiesProvider);
      ref.invalidate(propertyPaginationProvider);
      ref.invalidate(allPropertiesPaginationProvider);
      ref.invalidate(salePaginationProvider);
      ref.invalidate(rentalPaginationProvider);

      // Forcer le refresh du détail utilisé par PropertyQuickPreview
      final refreshedPropertyId = savedProperty.id.trim();
      if (refreshedPropertyId.isNotEmpty) {
        ref.invalidate(propertyDetailProvider(refreshedPropertyId));
      }

      setState(() => isSaving = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.property != null
                  ? 'Bien modifié avec succès'
                  : hadPendingPhotos
                  ? 'Bien créé avec succès. Upload des photos...'
                  : 'Bien créé avec succès',
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: hadPendingPhotos ? 3 : 2),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() {
        isSaving = false;
        errorMessage =
            'Erreur lors de ${widget.property != null ? "la modification" : "la création"} : ${e.toString()}';
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage!), backgroundColor: Colors.red),
        );
      }
    }
  }

  double? _parseNumber(String value) {
    if (value.isEmpty) return null;
    final cleaned = value.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(cleaned);
  }

  DateTime? _parseDate(String value) {
    if (value.trim().isEmpty) return null;
    return DateTime.tryParse(value.trim());
  }

  PropertyDemembrementDetails? _buildDemembrementDetails() {
    if (selectedTransactionType == TransactionType.sale ||
        selectedTransactionType == TransactionType.rental) {
      return null;
    }

    return PropertyDemembrementDetails(
      usufructType: usufructTypeController.text.trim().isEmpty
          ? 'Life'
          : usufructTypeController.text.trim(),
      useAutomaticBareme: useAutomaticBareme,
      usufructHolderBirthDate: _parseDate(
        usufructHolderBirthDateController.text,
      ),
      usufructEndDate: _parseDate(usufructEndDateController.text),
      usufructPercentage: _parseNumber(usufructPercentageController.text),
      bareOwnershipPercentage: _parseNumber(
        bareOwnershipPercentageController.text,
      ),
      fullOwnershipValue: _parseNumber(fullOwnershipValueController.text),
      usufructValue: _parseNumber(usufructValueController.text),
      bareOwnershipValue: _parseNumber(bareOwnershipValueController.text),
      bouquetAmount: _parseNumber(bouquetAmountController.text),
      monthlyAnnuity: _parseNumber(monthlyAnnuityController.text),
      annuityIndexationRule: annuityIndexationRuleController.text.trim().isEmpty
          ? null
          : annuityIndexationRuleController.text.trim(),
      numberOfHeads: int.tryParse(numberOfHeadsController.text.trim()),
      head1BirthDate: _parseDate(head1BirthDateController.text),
      head2BirthDate: _parseDate(head2BirthDateController.text),
      lifeAnnuityType: lifeAnnuityTypeController.text.trim().isEmpty
          ? null
          : lifeAnnuityTypeController.text.trim(),
      isAnnuityIndexed: isAnnuityIndexed,
      annuityIndexReference: annuityIndexReferenceController.text.trim().isEmpty
          ? null
          : annuityIndexReferenceController.text.trim(),
      annuityIndexPeriodicity:
          annuityIndexPeriodicityController.text.trim().isEmpty
          ? null
          : annuityIndexPeriodicityController.text.trim(),
      isAnnuityReversible: isAnnuityReversible,
      reversibilityRate: _parseNumber(reversibilityRateController.text),
      occupantChargesResponsibility:
          occupantChargesResponsibilityController.text.trim().isEmpty
          ? null
          : occupantChargesResponsibilityController.text.trim(),
      estimatedLifeExpectancyYears: _parseNumber(
        estimatedLifeExpectancyYearsController.text,
      ),
      referenceAge: int.tryParse(referenceAgeController.text.trim()),
      demembrementType: demembrementTypeController.text.trim().isEmpty
          ? null
          : demembrementTypeController.text.trim(),
      usufructDurationYears: int.tryParse(usufructDurationYearsController.text),
      plannedUsufructEndDate: _parseDate(plannedUsufructEndDateController.text),
      usufructBeneficiaryContactId:
          usufructBeneficiaryContactIdController.text.trim().isEmpty
          ? null
          : usufructBeneficiaryContactIdController.text.trim(),
      bareOwnershipBeneficiaryContactId:
          bareOwnershipBeneficiaryContactIdController.text.trim().isEmpty
          ? null
          : bareOwnershipBeneficiaryContactIdController.text.trim(),
      usufructShare: _parseNumber(usufructShareController.text),
      bareOwnershipShare: _parseNumber(bareOwnershipShareController.text),
      usufructRightType: usufructRightTypeController.text.trim().isEmpty
          ? null
          : usufructRightTypeController.text.trim(),
      canRentProperty: canRentProperty,
    );
  }

  String _dateToInput(DateTime? value) {
    if (value == null) return '';
    return value.toIso8601String().split('T').first;
  }

  List<PropertyFormStepId> _orderedVisibleSteps(
    List<PropertyFormStepId> visibleSteps, {
    required bool isEditing,
  }) {
    if (!isEditing || visibleSteps.length < 2) {
      return visibleSteps;
    }

    final reordered = List<PropertyFormStepId>.from(visibleSteps);
    reordered.remove(PropertyFormStepId.address);

    final insertIndex = reordered.contains(PropertyFormStepId.quickIntake)
        ? 1
        : 0;
    reordered.insert(insertIndex, PropertyFormStepId.address);

    return reordered;
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    final currentAgencyId = ref.watch(currentAgencyProvider);
    final isEditing = widget.property != null;
    final currentPropertyId = widget.property?.id;
    final propertyReference = propertyCodeController.text.trim();
    final potentialProspectsCount = widget.property?.potentialProspectsCount;
    final potentialProspectsLabel = isEditing && potentialProspectsCount != null
        ? '$potentialProspectsCount prospect${potentialProspectsCount == 1 ? '' : 's'} potentiels'
        : null;
    final selectedAgencyId = widget.property?.agencyId ?? currentAgencyId;
    final workflowEngine = ref.watch(propertyWorkflowEngineProvider);
    final workflow = workflowEngine.build(
      PropertyWorkflowInput(
        propertyType: selectedPropertyType,
        transactionType: selectedTransactionType,
        city: cityController.text,
        price: _parseNumber(priceController.text),
        livingArea: double.tryParse(livingAreaController.text),
      ),
    );
    final visibleSteps = _orderedVisibleSteps(
      workflow.visibleSteps,
      isEditing: isEditing,
    );

    final totalSteps = visibleSteps.length;
    final safeStep = _step >= totalSteps ? totalSteps - 1 : _step;
    if (_step != safeStep) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _step = safeStep);
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(isEditing ? 'Modifier le bien' : 'Nouveau bien'),
            if (propertyReference.isNotEmpty || potentialProspectsLabel != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    if (propertyReference.isNotEmpty)
                      PropertyReferenceBadge(
                        reference: propertyReference,
                        compact: true,
                        foregroundColor: Theme.of(
                          context,
                        ).appBarTheme.foregroundColor,
                        backgroundColor: Theme.of(
                          context,
                        ).appBarTheme.foregroundColor?.withValues(alpha: 0.12),
                        borderColor: Theme.of(
                          context,
                        ).appBarTheme.foregroundColor?.withValues(alpha: 0.18),
                      ),
                    if (potentialProspectsLabel != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          potentialProspectsLabel,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: Theme.of(
                                  context,
                                ).appBarTheme.foregroundColor,
                              ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        actions: [
          if (isEditing &&
              currentPropertyId != null &&
              currentPropertyId.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton.icon(
                onPressed: () {
                  Navigator.of(context).pushNamed(
                    '/social/multidiffusion',
                    arguments: {
                      'propertyId': currentPropertyId,
                      'propertyReference': propertyReference,
                    },
                  );
                },
                icon: const Icon(Icons.campaign_rounded),
                label: const Text('Multidiffusion'),
              ),
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isDesktop ? 800 : double.infinity,
          ),
          child: Column(
            children: [
              if (currentAgencyId == null && !isEditing)
                const AgencyWarningWidget(
                  message:
                      'Veuillez sélectionner une agence avant de créer un bien',
                ),
              Expanded(
                child: PropertyStepperWidget(
                  isDesktop: isDesktop,
                  currentStep: safeStep,
                  isSaving: isSaving,
                  isDisabled:
                      isSaving || (currentAgencyId == null && !isEditing),
                  isEditing: isEditing,
                  selectedAgencyId: selectedAgencyId,
                  onNextStep: () => _nextStep(visibleSteps),
                  onStepCancel: _prevStep,
                  onSubmit: _saveProperty,
                  onStepTapped: (step) {
                    if (step >= 0 && step < totalSteps) {
                      setState(() => _step = step);
                    }
                  },
                  visibleSteps: visibleSteps,
                  workflowHints: workflow.hints,
                  notaryFeesMin: workflow.notaryFeesMin,
                  notaryFeesMax: workflow.notaryFeesMax,
                  tenantFeesEstimate: workflow.tenantFeesEstimate,
                  formKeyQuick: _formKeyQuick,
                  formKeyStep1: _formKeyStep1,
                  formKeyStep3: _formKeyStep3,
                  titleController: titleController,
                  descriptionController: descriptionController,
                  priceController: priceController,
                  agencyFeesIncludedPriceController:
                      agencyFeesIncludedPriceController,
                  monthlyChargesController: monthlyChargesController,
                  propertyTaxController: propertyTaxController,
                  housingTaxController: housingTaxController,
                  agencyCommissionController: agencyCommissionController,
                  securityDepositController: securityDepositController,
                  averageAnnualChargesController:
                      averageAnnualChargesController,
                  chargeDetailsController: chargeDetailsController,
                  rentalAgencyFeesController: rentalAgencyFeesController,
                  minRentController: minRentController,
                  maxRentController: maxRentController,
                  rentalTypeController: rentalTypeController,
                  rentalDurationController: rentalDurationController,
                  hotWaterTypeController: hotWaterTypeController,
                  beddingsCountController: beddingsCountController,
                  minOccupantsController: minOccupantsController,
                  maxOccupantsController: maxOccupantsController,
                  tenantPercentageRentController:
                      tenantPercentageRentController,
                  tenantSelectionFeesController: tenantSelectionFeesController,
                  leaseWritingFeesController: leaseWritingFeesController,
                  fileFeesController: fileFeesController,
                  inventoryFeesController: inventoryFeesController,
                  otherAgencyFeesController: otherAgencyFeesController,
                  landlordPercentageRentController:
                      landlordPercentageRentController,
                  landlordSelectionFeesController:
                      landlordSelectionFeesController,
                  landlordLeaseWritingFeesController:
                      landlordLeaseWritingFeesController,
                  landlordFileFeesController: landlordFileFeesController,
                  landlordInventoryFeesController:
                      landlordInventoryFeesController,
                  landlordOtherAgencyFeesController:
                      landlordOtherAgencyFeesController,
                  landlordTotalFeesController: landlordTotalFeesController,
                  authorizedActivityController: authorizedActivityController,
                  legalFormController: legalFormController,
                  leaseTypeController: leaseTypeController,
                  chargePeriodicityController: chargePeriodicityController,
                  rentPeriodicityController: rentPeriodicityController,
                  paymentFrequencyController: paymentFrequencyController,
                  sectorController: sectorController,
                  publicTownController: publicTownController,
                  publicPostalCodeController: publicPostalCodeController,
                  propertyNatureController: propertyNatureController,
                  availableDateController: availableDateController,
                  reducedFeesDateController: reducedFeesDateController,
                  listedDateController: listedDateController,
                  soldDateController: soldDateController,
                  mandateTypeController: mandateTypeController,
                  mandateNumberController: mandateNumberController,
                  mandateStartDateController: mandateStartDateController,
                  mandateEndDateController: mandateEndDateController,
                  internalCodeController: internalCodeController,
                  propertyCodeController: propertyCodeController,
                  keyNumberController: keyNumberController,
                  landRegistryReferenceController:
                      landRegistryReferenceController,
                  lotNumberController: lotNumberController,
                  privateCommentController: privateCommentController,
                  ownerController: ownerController,
                  ownerDisplayNameController: ownerDisplayNameController,
                  buyerContactController: buyerContactController,
                  negotiatorUserIdController: negotiatorUserIdController,
                  ownerContactIdController: ownerContactIdController,
                  notaryContactIdController: notaryContactIdController,
                  syndicContactIdController: syndicContactIdController,
                  salesOriginController: salesOriginController,
                  saleReasonController: saleReasonController,
                  usufructTypeController: usufructTypeController,
                  usufructHolderBirthDateController:
                      usufructHolderBirthDateController,
                  usufructEndDateController: usufructEndDateController,
                  usufructPercentageController: usufructPercentageController,
                  bareOwnershipPercentageController:
                      bareOwnershipPercentageController,
                  fullOwnershipValueController: fullOwnershipValueController,
                  usufructValueController: usufructValueController,
                  bareOwnershipValueController: bareOwnershipValueController,
                  bouquetAmountController: bouquetAmountController,
                  monthlyAnnuityController: monthlyAnnuityController,
                  annuityIndexationRuleController:
                      annuityIndexationRuleController,
                  numberOfHeadsController: numberOfHeadsController,
                  head1BirthDateController: head1BirthDateController,
                  head2BirthDateController: head2BirthDateController,
                  lifeAnnuityTypeController: lifeAnnuityTypeController,
                  annuityIndexReferenceController:
                      annuityIndexReferenceController,
                  annuityIndexPeriodicityController:
                      annuityIndexPeriodicityController,
                  reversibilityRateController: reversibilityRateController,
                  occupantChargesResponsibilityController:
                      occupantChargesResponsibilityController,
                  estimatedLifeExpectancyYearsController:
                      estimatedLifeExpectancyYearsController,
                  referenceAgeController: referenceAgeController,
                  demembrementTypeController: demembrementTypeController,
                  usufructDurationYearsController:
                      usufructDurationYearsController,
                  plannedUsufructEndDateController:
                      plannedUsufructEndDateController,
                  usufructBeneficiaryContactIdController:
                      usufructBeneficiaryContactIdController,
                  bareOwnershipBeneficiaryContactIdController:
                      bareOwnershipBeneficiaryContactIdController,
                  usufructShareController: usufructShareController,
                  bareOwnershipShareController: bareOwnershipShareController,
                  usufructRightTypeController: usufructRightTypeController,
                  selectedPropertyType: selectedPropertyType,
                  onPropertyTypeChanged: (type) =>
                      setState(() => selectedPropertyType = type),
                  selectedTransactionType: selectedTransactionType,
                  onTransactionTypeChanged: (type) =>
                      setState(() => selectedTransactionType = type),
                  selectedStatus: selectedStatus,
                  onStatusChanged: (status) =>
                      setState(() => selectedStatus = status),
                  zoneTendue: zoneTendue,
                  onZoneTendueChanged: (value) =>
                      setState(() => zoneTendue = value),
                  interdictionLouer: interdictionLouer,
                  onInterdictionLouerChanged: (value) =>
                      setState(() => interdictionLouer = value),
                  isSignboardDisplayed: isSignboardDisplayed,
                  onIsSignboardDisplayedChanged: (value) =>
                      setState(() => isSignboardDisplayed = value),
                  isWindowDisplayEnabled: isWindowDisplayEnabled,
                  onIsWindowDisplayEnabledChanged: (value) =>
                      setState(() => isWindowDisplayEnabled = value),
                  propertyTaxChargedToTenant: propertyTaxChargedToTenant,
                  onPropertyTaxChargedToTenantChanged: (value) =>
                      setState(() => propertyTaxChargedToTenant = value),
                  autoCalculateTenantFees: autoCalculateTenantFees,
                  onAutoCalculateTenantFeesChanged: (value) =>
                      setState(() => autoCalculateTenantFees = value),
                  percentageBasedCalculation: percentageBasedCalculation,
                  onPercentageBasedCalculationChanged: (value) =>
                      setState(() => percentageBasedCalculation = value),
                  autoCalculateLandlordFees: autoCalculateLandlordFees,
                  onAutoCalculateLandlordFeesChanged: (value) =>
                      setState(() => autoCalculateLandlordFees = value),
                  landlordPercentageBasedCalculation:
                      landlordPercentageBasedCalculation,
                  onLandlordPercentageBasedCalculationChanged: (value) =>
                      setState(
                        () => landlordPercentageBasedCalculation = value,
                      ),
                  useAutomaticBareme: useAutomaticBareme,
                  onUseAutomaticBaremeChanged: (value) =>
                      setState(() => useAutomaticBareme = value),
                  isAnnuityIndexed: isAnnuityIndexed,
                  onIsAnnuityIndexedChanged: (value) =>
                      setState(() => isAnnuityIndexed = value),
                  isAnnuityReversible: isAnnuityReversible,
                  onIsAnnuityReversibleChanged: (value) =>
                      setState(() => isAnnuityReversible = value),
                  canRentProperty: canRentProperty,
                  onCanRentPropertyChanged: (value) =>
                      setState(() => canRentProperty = value),
                  livingAreaController: livingAreaController,
                  landAreaController: landAreaController,
                  roomsCountController: roomsCountController,
                  bedroomsCountController: bedroomsCountController,
                  bathroomsCountController: bathroomsCountController,
                  showerRoomsCountController: showerRoomsCountController,
                  toiletsCountController: toiletsCountController,
                  floorController: floorController,
                  buildingFloorsCountController: buildingFloorsCountController,
                  constructionYearController: constructionYearController,
                  constructionTypeController: constructionTypeController,
                  heatingTypeController: heatingTypeController,
                  kitchenTypeController: kitchenTypeController,
                  livingRoomAreaController: livingRoomAreaController,
                  terraceAreaController: terraceAreaController,
                  gardenAreaController: gardenAreaController,
                  cadastralAreaController: cadastralAreaController,
                  totalAreaController: totalAreaController,
                  totalFloorAreaController: totalFloorAreaController,
                  groundFootprintAreaController: groundFootprintAreaController,
                  groundFootprintController: groundFootprintController,
                  maxHeightController: maxHeightController,
                  setbackDistanceController: setbackDistanceController,
                  zoneAAreaController: zoneAAreaController,
                  floorAliasController: floorAliasController,
                  viewController: viewController,
                  exposureController: exposureController,
                  generalConditionController: generalConditionController,
                  isCoProperty: isCoProperty,
                  onIsCoPropertyChanged: (value) =>
                      setState(() => isCoProperty = value),
                  lotsCountController: lotsCountController,
                  coproAnnualChargesQuotaController:
                      coproAnnualChargesQuotaController,
                  coproTotalLotsController: coproTotalLotsController,
                  ongoingProceduresController: ongoingProceduresController,
                  nominationTypeController: nominationTypeController,
                  hasBackupPlan: hasBackupPlan,
                  onHasBackupPlanChanged: (value) =>
                      setState(() => hasBackupPlan = value),
                  isCarrezLaw: isCarrezLaw,
                  onIsCarrezLawChanged: (value) =>
                      setState(() => isCarrezLaw = value),
                  selectedEnergyLabel: selectedEnergyLabel,
                  onEnergyLabelChanged: (value) =>
                      setState(() => selectedEnergyLabel = value),
                  selectedClimateLabel: selectedClimateLabel,
                  onClimateLabelChanged: (value) =>
                      setState(() => selectedClimateLabel = value),
                  energyCostMinMaxController: energyCostMinMaxController,
                  energyReferenceYearController: energyReferenceYearController,
                  selectedOrientation: selectedOrientation,
                  onOrientationChanged: (orientation) =>
                      setState(() => selectedOrientation = orientation),
                  showFloorField: workflow.showFloorField,
                  showRoomFields: workflow.showRoomFields,
                  showLandAreaField: workflow.showLandAreaField,
                  streetNumberController: streetNumberController,
                  streetController: streetController,
                  postalCodeController: postalCodeController,
                  cityController: cityController,
                  districtController: districtController,
                  countryController: countryController,
                  roomDetails: _roomDetails,
                  onRoomsChanged: (rooms) =>
                      setState(() => _roomDetails = rooms),
                  photoUrls: _photoUrls,
                  onPhotosChanged: (urls) => setState(() => _photoUrls = urls),
                  propertyId: widget.property?.id,
                  photosWidgetKey: _photosWidgetKey,
                  mediaDataSource: ref.read(mediaRemoteDatasourceProvider),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
