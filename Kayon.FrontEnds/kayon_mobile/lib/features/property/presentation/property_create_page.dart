import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/entities/property.dart';
import 'providers/property_providers.dart';
import '../../agency/presentation/providers/agency_context_provider.dart';
import '../../../shared/widgets/agency_warning_widget.dart';
import '../../../shared/widgets/creation_reference_badge.dart';
import 'widgets/property_stepper_widget.dart';
import 'widgets/property_photos_widget.dart';
import 'providers/property_workflow_provider.dart';
import 'widgets/property_address_utils.dart';

        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            children: [
              if (currentAgencyId == null)
                const AgencyWarningWidget(
                  message:
                      'Veuillez sélectionner une agence avant de créer un bien',
                ),
              Expanded(
                child: PropertyStepperWidget(
                  isDesktop: isDesktop,
                  currentStep: safeStep,
                  isSaving: isSaving,
                  isDisabled: isSaving || currentAgencyId == null,
                  isEditing: false,
                  selectedAgencyId: currentAgencyId,
                  onNextStep: () => _nextStep(workflow.visibleSteps),
                  onStepCancel: _prevStep,
                  onSubmit: _saveProperty,
                  onStepTapped: (step) {
                    if (step >= 0 && step < totalSteps) {
                      setState(() => _step = step);
                    }
                  },
                  visibleSteps: workflow.visibleSteps,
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
                  onPropertyTypeChanged: onPropertyTypeChanged,
                  selectedTransactionType: selectedTransactionType,
                  onTransactionTypeChanged: onTransactionTypeChanged,
                  selectedStatus: selectedStatus,
                  onStatusChanged: onStatusChanged,
                  zoneTendue: zoneTendue,
                  onZoneTendueChanged: onZoneTendueChanged,
                  interdictionLouer: interdictionLouer,
                  onInterdictionLouerChanged: onInterdictionLouerChanged,
                  isSignboardDisplayed: isSignboardDisplayed,
                  onIsSignboardDisplayedChanged:
                      onIsSignboardDisplayedChanged,
                  isWindowDisplayEnabled: isWindowDisplayEnabled,
                  onIsWindowDisplayEnabledChanged:
                      onIsWindowDisplayEnabledChanged,
                  propertyTaxChargedToTenant: propertyTaxChargedToTenant,
                  onPropertyTaxChargedToTenantChanged:
                      onPropertyTaxChargedToTenantChanged,
                  autoCalculateTenantFees: autoCalculateTenantFees,
                  onAutoCalculateTenantFeesChanged:
                      onAutoCalculateTenantFeesChanged,
                  percentageBasedCalculation: percentageBasedCalculation,
                  onPercentageBasedCalculationChanged:
                      onPercentageBasedCalculationChanged,
                  autoCalculateLandlordFees: autoCalculateLandlordFees,
                  onAutoCalculateLandlordFeesChanged:
                      onAutoCalculateLandlordFeesChanged,
                  landlordPercentageBasedCalculation:
                      landlordPercentageBasedCalculation,
                  onLandlordPercentageBasedCalculationChanged:
                      onLandlordPercentageBasedCalculationChanged,
                  useAutomaticBareme: useAutomaticBareme,
                  onUseAutomaticBaremeChanged: onUseAutomaticBaremeChanged,
                  isAnnuityIndexed: isAnnuityIndexed,
                  onIsAnnuityIndexedChanged: onIsAnnuityIndexedChanged,
                  isAnnuityReversible: isAnnuityReversible,
                  onIsAnnuityReversibleChanged: onIsAnnuityReversibleChanged,
                  canRentProperty: canRentProperty,
                  onCanRentPropertyChanged: onCanRentPropertyChanged,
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
                  groundFootprintAreaController:
                      groundFootprintAreaController,
                  groundFootprintController: groundFootprintController,
                  maxHeightController: maxHeightController,
                  setbackDistanceController: setbackDistanceController,
                  zoneAAreaController: zoneAAreaController,
                  floorAliasController: floorAliasController,
                  viewController: viewController,
                  exposureController: exposureController,
                  generalConditionController: generalConditionController,
                  isCoProperty: isCoProperty,
                  onIsCoPropertyChanged: onIsCoPropertyChanged,
                  lotsCountController: lotsCountController,
                  coproAnnualChargesQuotaController:
                      coproAnnualChargesQuotaController,
                  coproTotalLotsController: coproTotalLotsController,
                  ongoingProceduresController: ongoingProceduresController,
                  nominationTypeController: nominationTypeController,
                  hasBackupPlan: hasBackupPlan,
                  onHasBackupPlanChanged: onHasBackupPlanChanged,
                  isCarrezLaw: isCarrezLaw,
                  onIsCarrezLawChanged: onIsCarrezLawChanged,
                  selectedEnergyLabel: selectedEnergyLabel,
                  onEnergyLabelChanged: onEnergyLabelChanged,
                  selectedClimateLabel: selectedClimateLabel,
                  onClimateLabelChanged: onClimateLabelChanged,
                  energyCostMinMaxController: energyCostMinMaxController,
                  energyReferenceYearController: energyReferenceYearController,
                  selectedOrientation: selectedOrientation,
                  onOrientationChanged: onOrientationChanged,
                  showFloorField: showFloorField,
                  showRoomFields: showRoomFields,
                  showLandAreaField: showLandAreaField,
                  streetNumberController: streetNumberController,
                  streetController: streetController,
                  postalCodeController: postalCodeController,
                  cityController: cityController,
                  districtController: districtController,
                  countryController: countryController,
                  roomDetails: roomDetails,
                  onRoomsChanged: onRoomsChanged,
                  photoUrls: photoUrls,
                  onPhotosChanged: onPhotosChanged,
                  propertyId: propertyId,
                  photosWidgetKey: photosWidgetKey,
                  mediaDataSource: mediaDataSource,
                ),
              ),
            ],
          ),
        ),
  // Step 5: Photos
  List<String> _photoUrls = [];
  String? _lastReservationKey;
  String? _pendingReservationKey;
  bool _isReservingReference = false;

  @override
  void initState() {
    super.initState();
    _roomDetails = [];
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

  Future<void> _reservePropertyReferenceIfNeeded({String? agencyId}) async {
    final selectedAgencyId = agencyId ?? ref.read(currentAgencyProvider);
    if (selectedAgencyId == null || selectedAgencyId.isEmpty) {
      if (propertyCodeController.text.isNotEmpty) {
        setState(() {
          propertyCodeController.clear();
          _lastReservationKey = null;
          _pendingReservationKey = null;
        });
      }
      return;
    }

    final reservationKey =
        '$selectedAgencyId-${selectedPropertyType.index}-${selectedTransactionType.index}';

    if (_lastReservationKey == reservationKey &&
        propertyCodeController.text.isNotEmpty) {
      return;
    }

    if (_isReservingReference) {
      _pendingReservationKey = reservationKey;
      return;
    }

    setState(() {
      _isReservingReference = true;
      _lastReservationKey = reservationKey;
    });

    try {
      final code = await ref
          .read(propertyRemoteDatasourceProvider)
          .reservePropertyReference(
            agencyId: selectedAgencyId,
            propertyType: selectedPropertyType.index,
            transactionType: selectedTransactionType.index,
          );

      if (!mounted) return;
      setState(() {
        propertyCodeController.text = code;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        propertyCodeController.clear();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isReservingReference = false;
        });

        final pendingKey = _pendingReservationKey;
        _pendingReservationKey = null;
        if (pendingKey != null && pendingKey != _lastReservationKey) {
          _reservePropertyReferenceIfNeeded();
        }
      }
    }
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
    final currentAgencyId = ref.read(currentAgencyProvider);
    if (currentAgencyId == null) {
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
        id: '',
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
        propertyCode:
            !_isReservingReference && propertyCodeController.text.isNotEmpty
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
            : null,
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
        negotiatorUserId: '', // Will be set by backend
        agencyId: currentAgencyId,
        medias: [],
        roomDetails: _roomDetails,
        createdAt: DateTime.now(),
      );

      // Appel du use case de création
      final createProperty = ref.read(createPropertyUseCaseProvider);
      await createProperty(property);

      // Invalider les providers pour rafraîchir les listes
      ref.invalidate(allPropertiesProvider);
      ref.invalidate(salePropertiesProvider);
      ref.invalidate(rentalPropertiesProvider);
      ref.invalidate(saleAndLifeAnnuityPropertiesProvider);

      setState(() => isSaving = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bien créé avec succès'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() {
        isSaving = false;
        errorMessage = 'Erreur lors de la création : ${e.toString()}';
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

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    final currentAgencyId = ref.watch(currentAgencyProvider);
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

    final totalSteps = workflow.visibleSteps.length;
    final safeStep = _step >= totalSteps ? totalSteps - 1 : _step;
    if (_step != safeStep) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _step = safeStep);
        }
      });
    }

    final reservationKey = currentAgencyId == null
        ? null
        : '$currentAgencyId-${selectedPropertyType.index}-${selectedTransactionType.index}';

    if (reservationKey != null &&
        reservationKey != _lastReservationKey &&
        !_isReservingReference) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _reservePropertyReferenceIfNeeded(agencyId: currentAgencyId);
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Nouveau bien'),
            if (currentAgencyId != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: _isReservingReference
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : CreationReferenceBadge(
                        reference: propertyCodeController.text.isNotEmpty
                            ? propertyCodeController.text
                            : 'Référence en attente',
                        label: 'Bien',
                        foregroundColor: Theme.of(
                          context,
                        ).appBarTheme.foregroundColor,
                        borderColor: Theme.of(
                          context,
                        ).appBarTheme.foregroundColor?.withValues(alpha: 0.18),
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
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 24 : 16,
            vertical: 12,
          ),
          child: Column(
            children: [
              if (currentAgencyId == null)
                const AgencyWarningWidget(
                  message:
                      'Veuillez sélectionner une agence avant de créer un bien',
                ),
              Expanded(
                child: PropertyStepperWidget(
                  isDesktop: isDesktop,
                  currentStep: safeStep,
                  isSaving: isSaving,
                  isDisabled: isSaving || currentAgencyId == null,
                  isEditing: false,
                  selectedAgencyId: currentAgencyId,
                  onNextStep: () => _nextStep(workflow.visibleSteps),
                  onStepCancel: _prevStep,
                  onSubmit: _saveProperty,
                  onStepTapped: (step) {
                    if (step >= 0 && step < totalSteps) {
                      setState(() => _step = step);
                    }
                  },
                  visibleSteps: workflow.visibleSteps,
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
                  onPropertyTypeChanged: (type) {
                    setState(() => selectedPropertyType = type);
                    _reservePropertyReferenceIfNeeded(
                      agencyId: currentAgencyId,
                    );
                  },
                  selectedTransactionType: selectedTransactionType,
                  onTransactionTypeChanged: (type) {
                    setState(() => selectedTransactionType = type);
                    _reservePropertyReferenceIfNeeded(
                      agencyId: currentAgencyId,
                    );
                  },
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
                  propertyId: null,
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
