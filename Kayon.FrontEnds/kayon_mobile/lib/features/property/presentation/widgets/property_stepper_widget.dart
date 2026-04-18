import 'package:flutter/material.dart';

import '../../domain/entities/property.dart';
import '../providers/property_workflow_provider.dart';
import '../../../../shared/widgets/form_widgets/bottom_form_controls.dart';
import '../../data/datasources/media_remote_datasource.dart';
import 'step_address.dart';
import 'step_characteristics.dart';
import 'step_general_info.dart';
import 'step_quick_intake.dart';
import 'step_rooms.dart';
import 'property_photos_widget.dart';

class PropertyStepperWidget extends StatelessWidget {
  final bool isDesktop;
  final int currentStep;
  final bool isSaving;
  final bool isDisabled;
  final bool isEditing;
  final String? selectedAgencyId;
  final VoidCallback onNextStep;
  final VoidCallback onStepCancel;
  final VoidCallback onSubmit;
  final Function(int) onStepTapped;

  final List<PropertyFormStepId> visibleSteps;
  final List<String> workflowHints;
  final double? notaryFeesMin;
  final double? notaryFeesMax;
  final double? tenantFeesEstimate;

  // Form keys
  final GlobalKey<FormState> formKeyQuick;
  final GlobalKey<FormState> formKeyStep1;
  final GlobalKey<FormState> formKeyStep3;

  // Step 1 controllers
  final TextEditingController titleController;
  final TextEditingController descriptionController;
  final TextEditingController priceController;
  final TextEditingController agencyFeesIncludedPriceController;
  final TextEditingController monthlyChargesController;
  final TextEditingController propertyTaxController;
  final TextEditingController housingTaxController;
  final TextEditingController agencyCommissionController;
  final TextEditingController securityDepositController;
  final TextEditingController averageAnnualChargesController;
  final TextEditingController chargeDetailsController;
  final TextEditingController rentalAgencyFeesController;
  final TextEditingController minRentController;
  final TextEditingController maxRentController;
  final TextEditingController rentalTypeController;
  final TextEditingController rentalDurationController;
  final TextEditingController hotWaterTypeController;
  final TextEditingController beddingsCountController;
  final TextEditingController minOccupantsController;
  final TextEditingController maxOccupantsController;
  final TextEditingController tenantPercentageRentController;
  final TextEditingController tenantSelectionFeesController;
  final TextEditingController leaseWritingFeesController;
  final TextEditingController fileFeesController;
  final TextEditingController inventoryFeesController;
  final TextEditingController otherAgencyFeesController;
  final TextEditingController landlordPercentageRentController;
  final TextEditingController landlordSelectionFeesController;
  final TextEditingController landlordLeaseWritingFeesController;
  final TextEditingController landlordFileFeesController;
  final TextEditingController landlordInventoryFeesController;
  final TextEditingController landlordOtherAgencyFeesController;
  final TextEditingController landlordTotalFeesController;
  final TextEditingController authorizedActivityController;
  final TextEditingController legalFormController;
  final TextEditingController leaseTypeController;
  final TextEditingController chargePeriodicityController;
  final TextEditingController rentPeriodicityController;
  final TextEditingController paymentFrequencyController;
  final TextEditingController sectorController;
  final TextEditingController publicTownController;
  final TextEditingController publicPostalCodeController;
  final TextEditingController propertyNatureController;
  final TextEditingController availableDateController;
  final TextEditingController reducedFeesDateController;
  final TextEditingController listedDateController;
  final TextEditingController soldDateController;
  final TextEditingController mandateTypeController;
  final TextEditingController mandateNumberController;
  final TextEditingController mandateStartDateController;
  final TextEditingController mandateEndDateController;
  final TextEditingController internalCodeController;
  final TextEditingController propertyCodeController;
  final TextEditingController keyNumberController;
  final TextEditingController landRegistryReferenceController;
  final TextEditingController lotNumberController;
  final TextEditingController privateCommentController;
  final TextEditingController ownerController;
  final TextEditingController ownerDisplayNameController;
  final TextEditingController buyerContactController;
  final TextEditingController negotiatorUserIdController;
  final TextEditingController ownerContactIdController;
  final TextEditingController notaryContactIdController;
  final TextEditingController syndicContactIdController;
  final TextEditingController salesOriginController;
  final TextEditingController saleReasonController;
  final TextEditingController usufructTypeController;
  final TextEditingController usufructHolderBirthDateController;
  final TextEditingController usufructEndDateController;
  final TextEditingController usufructPercentageController;
  final TextEditingController bareOwnershipPercentageController;
  final TextEditingController fullOwnershipValueController;
  final TextEditingController usufructValueController;
  final TextEditingController bareOwnershipValueController;
  final TextEditingController bouquetAmountController;
  final TextEditingController monthlyAnnuityController;
  final TextEditingController annuityIndexationRuleController;
  final TextEditingController numberOfHeadsController;
  final TextEditingController head1BirthDateController;
  final TextEditingController head2BirthDateController;
  final TextEditingController lifeAnnuityTypeController;
  final TextEditingController annuityIndexReferenceController;
  final TextEditingController annuityIndexPeriodicityController;
  final TextEditingController reversibilityRateController;
  final TextEditingController occupantChargesResponsibilityController;
  final TextEditingController estimatedLifeExpectancyYearsController;
  final TextEditingController referenceAgeController;
  final TextEditingController demembrementTypeController;
  final TextEditingController usufructDurationYearsController;
  final TextEditingController plannedUsufructEndDateController;
  final TextEditingController usufructBeneficiaryContactIdController;
  final TextEditingController bareOwnershipBeneficiaryContactIdController;
  final TextEditingController usufructShareController;
  final TextEditingController bareOwnershipShareController;
  final TextEditingController usufructRightTypeController;
  final PropertyType selectedPropertyType;
  final Function(PropertyType) onPropertyTypeChanged;
  final TransactionType selectedTransactionType;
  final Function(TransactionType) onTransactionTypeChanged;
  final PropertyStatus selectedStatus;
  final Function(PropertyStatus) onStatusChanged;
  final bool zoneTendue;
  final ValueChanged<bool> onZoneTendueChanged;
  final bool interdictionLouer;
  final ValueChanged<bool> onInterdictionLouerChanged;
  final bool isSignboardDisplayed;
  final ValueChanged<bool> onIsSignboardDisplayedChanged;
  final bool isWindowDisplayEnabled;
  final ValueChanged<bool> onIsWindowDisplayEnabledChanged;
  final bool propertyTaxChargedToTenant;
  final ValueChanged<bool> onPropertyTaxChargedToTenantChanged;
  final bool autoCalculateTenantFees;
  final ValueChanged<bool> onAutoCalculateTenantFeesChanged;
  final bool percentageBasedCalculation;
  final ValueChanged<bool> onPercentageBasedCalculationChanged;
  final bool autoCalculateLandlordFees;
  final ValueChanged<bool> onAutoCalculateLandlordFeesChanged;
  final bool landlordPercentageBasedCalculation;
  final ValueChanged<bool> onLandlordPercentageBasedCalculationChanged;
  final bool useAutomaticBareme;
  final ValueChanged<bool> onUseAutomaticBaremeChanged;
  final bool isAnnuityIndexed;
  final ValueChanged<bool> onIsAnnuityIndexedChanged;
  final bool isAnnuityReversible;
  final ValueChanged<bool> onIsAnnuityReversibleChanged;
  final bool? canRentProperty;
  final ValueChanged<bool?> onCanRentPropertyChanged;

  // Step 2 controllers
  final TextEditingController livingAreaController;
  final TextEditingController landAreaController;
  final TextEditingController roomsCountController;
  final TextEditingController bedroomsCountController;
  final TextEditingController bathroomsCountController;
  final TextEditingController showerRoomsCountController;
  final TextEditingController toiletsCountController;
  final TextEditingController floorController;
  final TextEditingController buildingFloorsCountController;
  final TextEditingController constructionYearController;
  final TextEditingController constructionTypeController;
  final TextEditingController heatingTypeController;
  final TextEditingController kitchenTypeController;
  final TextEditingController livingRoomAreaController;
  final TextEditingController terraceAreaController;
  final TextEditingController gardenAreaController;
  final TextEditingController cadastralAreaController;
  final TextEditingController totalAreaController;
  final TextEditingController totalFloorAreaController;
  final TextEditingController groundFootprintAreaController;
  final TextEditingController groundFootprintController;
  final TextEditingController maxHeightController;
  final TextEditingController setbackDistanceController;
  final TextEditingController zoneAAreaController;
  final TextEditingController floorAliasController;
  final TextEditingController viewController;
  final TextEditingController exposureController;
  final TextEditingController generalConditionController;
  final bool isCoProperty;
  final ValueChanged<bool> onIsCoPropertyChanged;
  final TextEditingController lotsCountController;
  final TextEditingController coproAnnualChargesQuotaController;
  final TextEditingController coproTotalLotsController;
  final TextEditingController ongoingProceduresController;
  final TextEditingController nominationTypeController;
  final bool hasBackupPlan;
  final ValueChanged<bool> onHasBackupPlanChanged;
  final bool isCarrezLaw;
  final ValueChanged<bool> onIsCarrezLawChanged;
  final String? selectedEnergyLabel;
  final ValueChanged<String?> onEnergyLabelChanged;
  final String? selectedClimateLabel;
  final ValueChanged<String?> onClimateLabelChanged;
  final TextEditingController energyCostMinMaxController;
  final TextEditingController energyReferenceYearController;
  final String? selectedOrientation;
  final Function(String?) onOrientationChanged;
  final bool showFloorField;
  final bool showRoomFields;
  final bool showLandAreaField;

  // Step 3 controllers
  final TextEditingController streetNumberController;
  final TextEditingController streetController;
  final TextEditingController postalCodeController;
  final TextEditingController cityController;
  final TextEditingController districtController;
  final TextEditingController countryController;

  // Step 4 - Rooms
  final List<PropertyRoom> roomDetails;
  final Function(List<PropertyRoom>) onRoomsChanged;

  // Step 5 - Photos
  final List<String> photoUrls;
  final Function(List<String>) onPhotosChanged;
  final String? propertyId;
  final GlobalKey<PropertyPhotosWidgetState> photosWidgetKey;
  final MediaRemoteDatasource mediaDataSource;

  const PropertyStepperWidget({
    super.key,
    required this.isDesktop,
    required this.currentStep,
    required this.isSaving,
    required this.isDisabled,
    required this.isEditing,
    required this.selectedAgencyId,
    required this.onNextStep,
    required this.onStepCancel,
    required this.onSubmit,
    required this.onStepTapped,
    required this.visibleSteps,
    required this.workflowHints,
    required this.notaryFeesMin,
    required this.notaryFeesMax,
    required this.tenantFeesEstimate,
    required this.formKeyQuick,
    required this.formKeyStep1,
    required this.formKeyStep3,
    required this.titleController,
    required this.descriptionController,
    required this.priceController,
    required this.agencyFeesIncludedPriceController,
    required this.monthlyChargesController,
    required this.propertyTaxController,
    required this.housingTaxController,
    required this.agencyCommissionController,
    required this.securityDepositController,
    required this.averageAnnualChargesController,
    required this.chargeDetailsController,
    required this.rentalAgencyFeesController,
    required this.minRentController,
    required this.maxRentController,
    required this.rentalTypeController,
    required this.rentalDurationController,
    required this.hotWaterTypeController,
    required this.beddingsCountController,
    required this.minOccupantsController,
    required this.maxOccupantsController,
    required this.tenantPercentageRentController,
    required this.tenantSelectionFeesController,
    required this.leaseWritingFeesController,
    required this.fileFeesController,
    required this.inventoryFeesController,
    required this.otherAgencyFeesController,
    required this.landlordPercentageRentController,
    required this.landlordSelectionFeesController,
    required this.landlordLeaseWritingFeesController,
    required this.landlordFileFeesController,
    required this.landlordInventoryFeesController,
    required this.landlordOtherAgencyFeesController,
    required this.landlordTotalFeesController,
    required this.authorizedActivityController,
    required this.legalFormController,
    required this.leaseTypeController,
    required this.chargePeriodicityController,
    required this.rentPeriodicityController,
    required this.paymentFrequencyController,
    required this.sectorController,
    required this.publicTownController,
    required this.publicPostalCodeController,
    required this.propertyNatureController,
    required this.availableDateController,
    required this.reducedFeesDateController,
    required this.listedDateController,
    required this.soldDateController,
    required this.mandateTypeController,
    required this.mandateNumberController,
    required this.mandateStartDateController,
    required this.mandateEndDateController,
    required this.internalCodeController,
    required this.propertyCodeController,
    required this.keyNumberController,
    required this.landRegistryReferenceController,
    required this.lotNumberController,
    required this.privateCommentController,
    required this.ownerController,
    required this.ownerDisplayNameController,
    required this.buyerContactController,
    required this.negotiatorUserIdController,
    required this.ownerContactIdController,
    required this.notaryContactIdController,
    required this.syndicContactIdController,
    required this.salesOriginController,
    required this.saleReasonController,
    required this.usufructTypeController,
    required this.usufructHolderBirthDateController,
    required this.usufructEndDateController,
    required this.usufructPercentageController,
    required this.bareOwnershipPercentageController,
    required this.fullOwnershipValueController,
    required this.usufructValueController,
    required this.bareOwnershipValueController,
    required this.bouquetAmountController,
    required this.monthlyAnnuityController,
    required this.annuityIndexationRuleController,
    required this.numberOfHeadsController,
    required this.head1BirthDateController,
    required this.head2BirthDateController,
    required this.lifeAnnuityTypeController,
    required this.annuityIndexReferenceController,
    required this.annuityIndexPeriodicityController,
    required this.reversibilityRateController,
    required this.occupantChargesResponsibilityController,
    required this.estimatedLifeExpectancyYearsController,
    required this.referenceAgeController,
    required this.demembrementTypeController,
    required this.usufructDurationYearsController,
    required this.plannedUsufructEndDateController,
    required this.usufructBeneficiaryContactIdController,
    required this.bareOwnershipBeneficiaryContactIdController,
    required this.usufructShareController,
    required this.bareOwnershipShareController,
    required this.usufructRightTypeController,
    required this.selectedPropertyType,
    required this.onPropertyTypeChanged,
    required this.selectedTransactionType,
    required this.onTransactionTypeChanged,
    required this.selectedStatus,
    required this.onStatusChanged,
    required this.zoneTendue,
    required this.onZoneTendueChanged,
    required this.interdictionLouer,
    required this.onInterdictionLouerChanged,
    required this.isSignboardDisplayed,
    required this.onIsSignboardDisplayedChanged,
    required this.isWindowDisplayEnabled,
    required this.onIsWindowDisplayEnabledChanged,
    required this.propertyTaxChargedToTenant,
    required this.onPropertyTaxChargedToTenantChanged,
    required this.autoCalculateTenantFees,
    required this.onAutoCalculateTenantFeesChanged,
    required this.percentageBasedCalculation,
    required this.onPercentageBasedCalculationChanged,
    required this.autoCalculateLandlordFees,
    required this.onAutoCalculateLandlordFeesChanged,
    required this.landlordPercentageBasedCalculation,
    required this.onLandlordPercentageBasedCalculationChanged,
    required this.useAutomaticBareme,
    required this.onUseAutomaticBaremeChanged,
    required this.isAnnuityIndexed,
    required this.onIsAnnuityIndexedChanged,
    required this.isAnnuityReversible,
    required this.onIsAnnuityReversibleChanged,
    required this.canRentProperty,
    required this.onCanRentPropertyChanged,
    required this.livingAreaController,
    required this.landAreaController,
    required this.roomsCountController,
    required this.bedroomsCountController,
    required this.bathroomsCountController,
    required this.showerRoomsCountController,
    required this.toiletsCountController,
    required this.floorController,
    required this.buildingFloorsCountController,
    required this.constructionYearController,
    required this.constructionTypeController,
    required this.heatingTypeController,
    required this.kitchenTypeController,
    required this.livingRoomAreaController,
    required this.terraceAreaController,
    required this.gardenAreaController,
    required this.cadastralAreaController,
    required this.totalAreaController,
    required this.totalFloorAreaController,
    required this.groundFootprintAreaController,
    required this.groundFootprintController,
    required this.maxHeightController,
    required this.setbackDistanceController,
    required this.zoneAAreaController,
    required this.floorAliasController,
    required this.viewController,
    required this.exposureController,
    required this.generalConditionController,
    required this.isCoProperty,
    required this.onIsCoPropertyChanged,
    required this.lotsCountController,
    required this.coproAnnualChargesQuotaController,
    required this.coproTotalLotsController,
    required this.ongoingProceduresController,
    required this.nominationTypeController,
    required this.hasBackupPlan,
    required this.onHasBackupPlanChanged,
    required this.isCarrezLaw,
    required this.onIsCarrezLawChanged,
    required this.selectedEnergyLabel,
    required this.onEnergyLabelChanged,
    required this.selectedClimateLabel,
    required this.onClimateLabelChanged,
    required this.energyCostMinMaxController,
    required this.energyReferenceYearController,
    required this.streetNumberController,
    required this.selectedOrientation,
    required this.onOrientationChanged,
    required this.showFloorField,
    required this.showRoomFields,
    required this.showLandAreaField,
    required this.streetController,
    required this.postalCodeController,
    required this.cityController,
    required this.districtController,
    required this.countryController,
    required this.roomDetails,
    required this.onRoomsChanged,
    required this.photoUrls,
    required this.onPhotosChanged,
    this.propertyId,
    required this.photosWidgetKey,
    required this.mediaDataSource,
  });

  @override
  Widget build(BuildContext context) {
    final steps = _buildSteps();
    final safeCurrentStep = steps.isEmpty
        ? 0
        : currentStep.clamp(0, steps.length - 1).toInt();

    return Column(
      children: [
        Expanded(
          child: Stepper(
            type: isDesktop ? StepperType.horizontal : StepperType.vertical,
            currentStep: safeCurrentStep,
            onStepTapped: onStepTapped,
            controlsBuilder: (context, details) => const SizedBox.shrink(),
            steps: steps,
          ),
        ),
        BottomFormControls(
          currentStep: safeCurrentStep,
          totalSteps: steps.length,
          isSaving: isSaving,
          isDisabled: isDisabled,
          onPrevious: safeCurrentStep == 0 ? null : onStepCancel,
          onNext: safeCurrentStep == steps.length - 1 ? onSubmit : onNextStep,
          finalLabel: isEditing ? 'Modifier le bien' : 'Créer le bien',
          savingLabel: isEditing ? 'Modification...' : 'Création...',
        ),
      ],
    );
  }

  List<Step> _buildSteps() {
    bool isStepActive(PropertyFormStepId stepId) {
      final index = visibleSteps.indexOf(stepId);
      if (index == -1) {
        return false;
      }

      return currentStep >= index;
    }

    final allSteps = <PropertyFormStepId, Step>{
      PropertyFormStepId.quickIntake: Step(
        title: const Text('Démarrage'),
        content: Form(
          key: formKeyQuick,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _WorkflowHints(
                hints: workflowHints,
                notaryFeesMin: notaryFeesMin,
                notaryFeesMax: notaryFeesMax,
                tenantFeesEstimate: tenantFeesEstimate,
              ),
              StepQuickIntake(
                titleController: titleController,
                priceController: priceController,
                livingAreaController: livingAreaController,
                roomsCountController: roomsCountController,
                isEditing: isEditing,
                selectedPropertyType: selectedPropertyType,
                onPropertyTypeChanged: onPropertyTypeChanged,
                selectedTransactionType: selectedTransactionType,
                onTransactionTypeChanged: onTransactionTypeChanged,
                selectedStatus: selectedStatus,
                onStatusChanged: onStatusChanged,
              ),
            ],
          ),
        ),
        isActive: isStepActive(PropertyFormStepId.quickIntake),
      ),
      PropertyFormStepId.general: Step(
        title: const Text('Détails avancés'),
        content: Form(
          key: formKeyStep1,
          child: StepGeneralInfo(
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
            averageAnnualChargesController: averageAnnualChargesController,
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
            tenantPercentageRentController: tenantPercentageRentController,
            tenantSelectionFeesController: tenantSelectionFeesController,
            leaseWritingFeesController: leaseWritingFeesController,
            fileFeesController: fileFeesController,
            inventoryFeesController: inventoryFeesController,
            otherAgencyFeesController: otherAgencyFeesController,
            landlordPercentageRentController: landlordPercentageRentController,
            landlordSelectionFeesController: landlordSelectionFeesController,
            landlordLeaseWritingFeesController:
                landlordLeaseWritingFeesController,
            landlordFileFeesController: landlordFileFeesController,
            landlordInventoryFeesController: landlordInventoryFeesController,
            landlordOtherAgencyFeesController:
                landlordOtherAgencyFeesController,
            landlordTotalFeesController: landlordTotalFeesController,
            authorizedActivityController: authorizedActivityController,
            legalFormController: legalFormController,
            leaseTypeController: leaseTypeController,
            chargePeriodicityController: chargePeriodicityController,
            rentPeriodicityController: rentPeriodicityController,
            paymentFrequencyController: paymentFrequencyController,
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
            landRegistryReferenceController: landRegistryReferenceController,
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
            annuityIndexationRuleController: annuityIndexationRuleController,
            numberOfHeadsController: numberOfHeadsController,
            head1BirthDateController: head1BirthDateController,
            head2BirthDateController: head2BirthDateController,
            lifeAnnuityTypeController: lifeAnnuityTypeController,
            annuityIndexReferenceController: annuityIndexReferenceController,
            annuityIndexPeriodicityController:
                annuityIndexPeriodicityController,
            reversibilityRateController: reversibilityRateController,
            occupantChargesResponsibilityController:
                occupantChargesResponsibilityController,
            estimatedLifeExpectancyYearsController:
                estimatedLifeExpectancyYearsController,
            referenceAgeController: referenceAgeController,
            demembrementTypeController: demembrementTypeController,
            usufructDurationYearsController: usufructDurationYearsController,
            plannedUsufructEndDateController: plannedUsufructEndDateController,
            usufructBeneficiaryContactIdController:
                usufructBeneficiaryContactIdController,
            bareOwnershipBeneficiaryContactIdController:
                bareOwnershipBeneficiaryContactIdController,
            usufructShareController: usufructShareController,
            bareOwnershipShareController: bareOwnershipShareController,
            usufructRightTypeController: usufructRightTypeController,
            isEditing: isEditing,
            selectedAgencyId: selectedAgencyId,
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
            onIsSignboardDisplayedChanged: onIsSignboardDisplayedChanged,
            isWindowDisplayEnabled: isWindowDisplayEnabled,
            onIsWindowDisplayEnabledChanged: onIsWindowDisplayEnabledChanged,
            propertyTaxChargedToTenant: propertyTaxChargedToTenant,
            onPropertyTaxChargedToTenantChanged:
                onPropertyTaxChargedToTenantChanged,
            autoCalculateTenantFees: autoCalculateTenantFees,
            onAutoCalculateTenantFeesChanged: onAutoCalculateTenantFeesChanged,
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
          ),
        ),
        isActive: isStepActive(PropertyFormStepId.general),
      ),
      PropertyFormStepId.characteristics: Step(
        title: const Text('Caractéristiques'),
        content: StepCharacteristics(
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
          onIsCoPropertyChanged: onIsCoPropertyChanged,
          lotsCountController: lotsCountController,
          coproAnnualChargesQuotaController: coproAnnualChargesQuotaController,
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
        ),
        isActive: isStepActive(PropertyFormStepId.characteristics),
      ),
      PropertyFormStepId.address: Step(
        title: const Text('Adresse'),
        content: Form(
          key: formKeyStep3,
          child: StepAddress(
            streetNumberController: streetNumberController,
            streetController: streetController,
            postalCodeController: postalCodeController,
            cityController: cityController,
            districtController: districtController,
            countryController: countryController,
            sectorController: sectorController,
            publicTownController: publicTownController,
            publicPostalCodeController: publicPostalCodeController,
          ),
        ),
        isActive: isStepActive(PropertyFormStepId.address),
      ),
      PropertyFormStepId.rooms: Step(
        title: const Text('Pièces'),
        content: StepRooms(rooms: roomDetails, onRoomsChanged: onRoomsChanged),
        isActive: isStepActive(PropertyFormStepId.rooms),
      ),
      PropertyFormStepId.photos: Step(
        title: const Text('Photos'),
        content: PropertyPhotosWidget(
          key: photosWidgetKey,
          propertyId: propertyId,
          initialPhotoUrls: photoUrls,
          mediaDataSource: mediaDataSource,
          onPhotosUploaded: (urls) {
            onPhotosChanged([...photoUrls, ...urls]);
          },
          onPhotoDeleted: (url) {
            final updated = List<String>.from(photoUrls);
            updated.remove(url);
            onPhotosChanged(updated);
          },
          onPhotosReordered: onPhotosChanged,
        ),
        isActive: isStepActive(PropertyFormStepId.photos),
      ),
    };

    return visibleSteps
        .where(allSteps.containsKey)
        .map((stepId) => allSteps[stepId]!)
        .toList();
  }
}

class _WorkflowHints extends StatelessWidget {
  const _WorkflowHints({
    required this.hints,
    required this.notaryFeesMin,
    required this.notaryFeesMax,
    required this.tenantFeesEstimate,
  });

  final List<String> hints;
  final double? notaryFeesMin;
  final double? notaryFeesMax;
  final double? tenantFeesEstimate;

  @override
  Widget build(BuildContext context) {
    if (hints.isEmpty &&
        notaryFeesMin == null &&
        notaryFeesMax == null &&
        tenantFeesEstimate == null) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Suggestions intelligentes',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          for (final hint in hints)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text('- $hint', style: theme.textTheme.bodySmall),
            ),
          if (notaryFeesMin != null && notaryFeesMax != null)
            Text(
              'Estimation frais de notaire: ${notaryFeesMin!.round()} EUR - ${notaryFeesMax!.round()} EUR',
              style: theme.textTheme.bodySmall,
            ),
          if (tenantFeesEstimate != null)
            Text(
              'Estimation honoraires locataire: ${tenantFeesEstimate!.round()} EUR',
              style: theme.textTheme.bodySmall,
            ),
        ],
      ),
    );
  }
}
