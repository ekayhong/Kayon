import 'package:flutter/material.dart';

import '../../domain/entities/property.dart';
import '../providers/property_workflow_provider.dart';
import '../../data/datasources/media_remote_datasource.dart';
import 'step_address.dart';
import 'step_characteristics.dart';
import 'step_general_info.dart';
import 'step_quick_intake.dart';
import 'step_rooms.dart';
import 'property_photos_widget.dart';

class PropertyStepperWidget extends StatefulWidget {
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
  State<PropertyStepperWidget> createState() => _PropertyStepperWidgetState();
}

// ── Tab spec ──────────────────────────────────────────────────────────────────

class _PropertyTabSpec {
  final PropertyFormStepId id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;

  const _PropertyTabSpec({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
  });
}

const _kTabSpecs = <PropertyFormStepId, _PropertyTabSpec>{
  PropertyFormStepId.quickIntake: _PropertyTabSpec(
    id: PropertyFormStepId.quickIntake,
    title: 'Démarrage',
    subtitle: 'Type et prix',
    icon: Icons.rocket_launch_outlined,
    accentColor: Color(0xFF2563EB),
  ),
  PropertyFormStepId.general: _PropertyTabSpec(
    id: PropertyFormStepId.general,
    title: 'Détails',
    subtitle: 'Infos avancées',
    icon: Icons.description_outlined,
    accentColor: Color(0xFF0F766E),
  ),
  PropertyFormStepId.characteristics: _PropertyTabSpec(
    id: PropertyFormStepId.characteristics,
    title: 'Caractéristiques',
    subtitle: 'Surface et pièces',
    icon: Icons.straighten_outlined,
    accentColor: Color(0xFFB45309),
  ),
  PropertyFormStepId.address: _PropertyTabSpec(
    id: PropertyFormStepId.address,
    title: 'Adresse',
    subtitle: 'Localisation',
    icon: Icons.location_on_outlined,
    accentColor: Color(0xFF7C3AED),
  ),
  PropertyFormStepId.rooms: _PropertyTabSpec(
    id: PropertyFormStepId.rooms,
    title: 'Pièces',
    subtitle: 'Détail des pièces',
    icon: Icons.meeting_room_outlined,
    accentColor: Color(0xFFDB2777),
  ),
  PropertyFormStepId.photos: _PropertyTabSpec(
    id: PropertyFormStepId.photos,
    title: 'Photos',
    subtitle: 'Médias',
    icon: Icons.photo_library_outlined,
    accentColor: Color(0xFF059669),
  ),
};

// ── State ─────────────────────────────────────────────────────────────────────

class _PropertyStepperWidgetState extends State<PropertyStepperWidget>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late List<PropertyFormStepId> _lastVisibleSteps;

  @override
  void initState() {
    super.initState();
    _lastVisibleSteps = widget.visibleSteps;
    _tabController = TabController(
      length: widget.visibleSteps.length,
      vsync: this,
      initialIndex: widget.currentStep.clamp(
        0,
        (widget.visibleSteps.length - 1).clamp(0, 999),
      ),
    );
    _tabController.addListener(_onTabChanged);
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) return;
    widget.onStepTapped(_tabController.index);
  }

  @override
  void didUpdateWidget(PropertyStepperWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Rebuild controller if visible steps changed
    if (widget.visibleSteps.length != _lastVisibleSteps.length ||
        !_listsEqual(widget.visibleSteps, _lastVisibleSteps)) {
      _lastVisibleSteps = widget.visibleSteps;
      _tabController.removeListener(_onTabChanged);
      _tabController.dispose();
      _tabController = TabController(
        length: widget.visibleSteps.length,
        vsync: this,
        initialIndex: widget.currentStep.clamp(
          0,
          (widget.visibleSteps.length - 1).clamp(0, 999),
        ),
      );
      _tabController.addListener(_onTabChanged);
    } else if (widget.currentStep != oldWidget.currentStep) {
      final safeIndex = widget.currentStep.clamp(
        0,
        widget.visibleSteps.length - 1,
      );
      if (_tabController.index != safeIndex) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || _tabController.index == safeIndex) return;
          _tabController.animateTo(safeIndex);
        });
      }
    }
  }

  bool _listsEqual(List<PropertyFormStepId> a, List<PropertyFormStepId> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final visibleSpecs = widget.visibleSteps
        .map((id) => _kTabSpecs[id])
        .whereType<_PropertyTabSpec>()
        .toList();
    final stepContents = _buildStepContents();
    final safeStep = widget.currentStep.clamp(
      0,
      (widget.visibleSteps.length - 1).clamp(0, 999),
    );
    final isLastStep = safeStep == widget.visibleSteps.length - 1;

    return Column(
      children: [
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withValues(
                alpha: 0.55,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelColor: colorScheme.onSurface,
                unselectedLabelColor: colorScheme.onSurfaceVariant,
                indicator: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                tabs: visibleSpecs
                    .map((spec) => Tab(child: _PropertyTabLabel(spec: spec)))
                    .toList(growable: false),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TabBarView(
              controller: _tabController,
              children: List.generate(visibleSpecs.length, (i) {
                final spec = visibleSpecs[i];
                final content = stepContents[spec.id];
                if (content == null) return const SizedBox.shrink();
                return _PropertySectionShell(spec: spec, child: content);
              }),
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Container(
            decoration: BoxDecoration(
              color: colorScheme.surface,
              border: Border(
                top: BorderSide(color: colorScheme.outlineVariant, width: 1),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Row(
              children: [
                if (safeStep > 0) ...[
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: widget.isDisabled ? null : widget.onStepCancel,
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Précédent'),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: widget.isDisabled
                        ? null
                        : isLastStep
                        ? widget.onSubmit
                        : widget.onNextStep,
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      child: Icon(
                        widget.isSaving
                            ? Icons.hourglass_top
                            : isLastStep
                            ? Icons.check
                            : Icons.arrow_forward,
                        key: ValueKey<String>(
                          widget.isSaving
                              ? 'saving'
                              : isLastStep
                              ? 'done'
                              : 'next',
                        ),
                      ),
                    ),
                    label: Text(
                      widget.isSaving
                          ? (widget.isEditing
                                ? 'Modification...'
                                : 'Création...')
                          : isLastStep
                          ? (widget.isEditing
                                ? 'Modifier le bien'
                                : 'Créer le bien')
                          : 'Suivant',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Map<PropertyFormStepId, Widget> _buildStepContents() {
    return <PropertyFormStepId, Widget>{
      PropertyFormStepId.quickIntake: Form(
        key: widget.formKeyQuick,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _WorkflowHints(
              hints: widget.workflowHints,
              notaryFeesMin: widget.notaryFeesMin,
              notaryFeesMax: widget.notaryFeesMax,
              tenantFeesEstimate: widget.tenantFeesEstimate,
            ),
            StepQuickIntake(
              titleController: widget.titleController,
              priceController: widget.priceController,
              livingAreaController: widget.livingAreaController,
              roomsCountController: widget.roomsCountController,
              isEditing: widget.isEditing,
              selectedPropertyType: widget.selectedPropertyType,
              onPropertyTypeChanged: widget.onPropertyTypeChanged,
              selectedTransactionType: widget.selectedTransactionType,
              onTransactionTypeChanged: widget.onTransactionTypeChanged,
              selectedStatus: widget.selectedStatus,
              onStatusChanged: widget.onStatusChanged,
            ),
          ],
        ),
      ),
      PropertyFormStepId.general: Form(
        key: widget.formKeyStep1,
        child: StepGeneralInfo(
          titleController: widget.titleController,
          descriptionController: widget.descriptionController,
          priceController: widget.priceController,
          agencyFeesIncludedPriceController:
              widget.agencyFeesIncludedPriceController,
          monthlyChargesController: widget.monthlyChargesController,
          propertyTaxController: widget.propertyTaxController,
          housingTaxController: widget.housingTaxController,
          agencyCommissionController: widget.agencyCommissionController,
          securityDepositController: widget.securityDepositController,
          averageAnnualChargesController: widget.averageAnnualChargesController,
          chargeDetailsController: widget.chargeDetailsController,
          rentalAgencyFeesController: widget.rentalAgencyFeesController,
          minRentController: widget.minRentController,
          maxRentController: widget.maxRentController,
          rentalTypeController: widget.rentalTypeController,
          rentalDurationController: widget.rentalDurationController,
          hotWaterTypeController: widget.hotWaterTypeController,
          beddingsCountController: widget.beddingsCountController,
          minOccupantsController: widget.minOccupantsController,
          maxOccupantsController: widget.maxOccupantsController,
          tenantPercentageRentController: widget.tenantPercentageRentController,
          tenantSelectionFeesController: widget.tenantSelectionFeesController,
          leaseWritingFeesController: widget.leaseWritingFeesController,
          fileFeesController: widget.fileFeesController,
          inventoryFeesController: widget.inventoryFeesController,
          otherAgencyFeesController: widget.otherAgencyFeesController,
          landlordPercentageRentController:
              widget.landlordPercentageRentController,
          landlordSelectionFeesController:
              widget.landlordSelectionFeesController,
          landlordLeaseWritingFeesController:
              widget.landlordLeaseWritingFeesController,
          landlordFileFeesController: widget.landlordFileFeesController,
          landlordInventoryFeesController:
              widget.landlordInventoryFeesController,
          landlordOtherAgencyFeesController:
              widget.landlordOtherAgencyFeesController,
          landlordTotalFeesController: widget.landlordTotalFeesController,
          authorizedActivityController: widget.authorizedActivityController,
          legalFormController: widget.legalFormController,
          leaseTypeController: widget.leaseTypeController,
          chargePeriodicityController: widget.chargePeriodicityController,
          rentPeriodicityController: widget.rentPeriodicityController,
          paymentFrequencyController: widget.paymentFrequencyController,
          propertyNatureController: widget.propertyNatureController,
          availableDateController: widget.availableDateController,
          reducedFeesDateController: widget.reducedFeesDateController,
          listedDateController: widget.listedDateController,
          soldDateController: widget.soldDateController,
          mandateTypeController: widget.mandateTypeController,
          mandateNumberController: widget.mandateNumberController,
          mandateStartDateController: widget.mandateStartDateController,
          mandateEndDateController: widget.mandateEndDateController,
          internalCodeController: widget.internalCodeController,
          propertyCodeController: widget.propertyCodeController,
          keyNumberController: widget.keyNumberController,
          landRegistryReferenceController:
              widget.landRegistryReferenceController,
          lotNumberController: widget.lotNumberController,
          privateCommentController: widget.privateCommentController,
          ownerController: widget.ownerController,
          ownerDisplayNameController: widget.ownerDisplayNameController,
          buyerContactController: widget.buyerContactController,
          negotiatorUserIdController: widget.negotiatorUserIdController,
          ownerContactIdController: widget.ownerContactIdController,
          notaryContactIdController: widget.notaryContactIdController,
          syndicContactIdController: widget.syndicContactIdController,
          salesOriginController: widget.salesOriginController,
          saleReasonController: widget.saleReasonController,
          usufructTypeController: widget.usufructTypeController,
          usufructHolderBirthDateController:
              widget.usufructHolderBirthDateController,
          usufructEndDateController: widget.usufructEndDateController,
          usufructPercentageController: widget.usufructPercentageController,
          bareOwnershipPercentageController:
              widget.bareOwnershipPercentageController,
          fullOwnershipValueController: widget.fullOwnershipValueController,
          usufructValueController: widget.usufructValueController,
          bareOwnershipValueController: widget.bareOwnershipValueController,
          bouquetAmountController: widget.bouquetAmountController,
          monthlyAnnuityController: widget.monthlyAnnuityController,
          annuityIndexationRuleController:
              widget.annuityIndexationRuleController,
          numberOfHeadsController: widget.numberOfHeadsController,
          head1BirthDateController: widget.head1BirthDateController,
          head2BirthDateController: widget.head2BirthDateController,
          lifeAnnuityTypeController: widget.lifeAnnuityTypeController,
          annuityIndexReferenceController:
              widget.annuityIndexReferenceController,
          annuityIndexPeriodicityController:
              widget.annuityIndexPeriodicityController,
          reversibilityRateController: widget.reversibilityRateController,
          occupantChargesResponsibilityController:
              widget.occupantChargesResponsibilityController,
          estimatedLifeExpectancyYearsController:
              widget.estimatedLifeExpectancyYearsController,
          referenceAgeController: widget.referenceAgeController,
          demembrementTypeController: widget.demembrementTypeController,
          usufructDurationYearsController:
              widget.usufructDurationYearsController,
          plannedUsufructEndDateController:
              widget.plannedUsufructEndDateController,
          usufructBeneficiaryContactIdController:
              widget.usufructBeneficiaryContactIdController,
          bareOwnershipBeneficiaryContactIdController:
              widget.bareOwnershipBeneficiaryContactIdController,
          usufructShareController: widget.usufructShareController,
          bareOwnershipShareController: widget.bareOwnershipShareController,
          usufructRightTypeController: widget.usufructRightTypeController,
          isEditing: widget.isEditing,
          selectedAgencyId: widget.selectedAgencyId,
          selectedPropertyType: widget.selectedPropertyType,
          onPropertyTypeChanged: widget.onPropertyTypeChanged,
          selectedTransactionType: widget.selectedTransactionType,
          onTransactionTypeChanged: widget.onTransactionTypeChanged,
          selectedStatus: widget.selectedStatus,
          onStatusChanged: widget.onStatusChanged,
          zoneTendue: widget.zoneTendue,
          onZoneTendueChanged: widget.onZoneTendueChanged,
          interdictionLouer: widget.interdictionLouer,
          onInterdictionLouerChanged: widget.onInterdictionLouerChanged,
          isSignboardDisplayed: widget.isSignboardDisplayed,
          onIsSignboardDisplayedChanged: widget.onIsSignboardDisplayedChanged,
          isWindowDisplayEnabled: widget.isWindowDisplayEnabled,
          onIsWindowDisplayEnabledChanged:
              widget.onIsWindowDisplayEnabledChanged,
          propertyTaxChargedToTenant: widget.propertyTaxChargedToTenant,
          onPropertyTaxChargedToTenantChanged:
              widget.onPropertyTaxChargedToTenantChanged,
          autoCalculateTenantFees: widget.autoCalculateTenantFees,
          onAutoCalculateTenantFeesChanged:
              widget.onAutoCalculateTenantFeesChanged,
          percentageBasedCalculation: widget.percentageBasedCalculation,
          onPercentageBasedCalculationChanged:
              widget.onPercentageBasedCalculationChanged,
          autoCalculateLandlordFees: widget.autoCalculateLandlordFees,
          onAutoCalculateLandlordFeesChanged:
              widget.onAutoCalculateLandlordFeesChanged,
          landlordPercentageBasedCalculation:
              widget.landlordPercentageBasedCalculation,
          onLandlordPercentageBasedCalculationChanged:
              widget.onLandlordPercentageBasedCalculationChanged,
          useAutomaticBareme: widget.useAutomaticBareme,
          onUseAutomaticBaremeChanged: widget.onUseAutomaticBaremeChanged,
          isAnnuityIndexed: widget.isAnnuityIndexed,
          onIsAnnuityIndexedChanged: widget.onIsAnnuityIndexedChanged,
          isAnnuityReversible: widget.isAnnuityReversible,
          onIsAnnuityReversibleChanged: widget.onIsAnnuityReversibleChanged,
          canRentProperty: widget.canRentProperty,
          onCanRentPropertyChanged: widget.onCanRentPropertyChanged,
        ),
      ),
      PropertyFormStepId.characteristics: StepCharacteristics(
        livingAreaController: widget.livingAreaController,
        landAreaController: widget.landAreaController,
        roomsCountController: widget.roomsCountController,
        bedroomsCountController: widget.bedroomsCountController,
        bathroomsCountController: widget.bathroomsCountController,
        showerRoomsCountController: widget.showerRoomsCountController,
        toiletsCountController: widget.toiletsCountController,
        floorController: widget.floorController,
        buildingFloorsCountController: widget.buildingFloorsCountController,
        constructionYearController: widget.constructionYearController,
        constructionTypeController: widget.constructionTypeController,
        heatingTypeController: widget.heatingTypeController,
        kitchenTypeController: widget.kitchenTypeController,
        livingRoomAreaController: widget.livingRoomAreaController,
        terraceAreaController: widget.terraceAreaController,
        gardenAreaController: widget.gardenAreaController,
        cadastralAreaController: widget.cadastralAreaController,
        totalAreaController: widget.totalAreaController,
        totalFloorAreaController: widget.totalFloorAreaController,
        groundFootprintAreaController: widget.groundFootprintAreaController,
        groundFootprintController: widget.groundFootprintController,
        maxHeightController: widget.maxHeightController,
        setbackDistanceController: widget.setbackDistanceController,
        zoneAAreaController: widget.zoneAAreaController,
        floorAliasController: widget.floorAliasController,
        viewController: widget.viewController,
        exposureController: widget.exposureController,
        generalConditionController: widget.generalConditionController,
        isCoProperty: widget.isCoProperty,
        onIsCoPropertyChanged: widget.onIsCoPropertyChanged,
        lotsCountController: widget.lotsCountController,
        coproAnnualChargesQuotaController:
            widget.coproAnnualChargesQuotaController,
        coproTotalLotsController: widget.coproTotalLotsController,
        ongoingProceduresController: widget.ongoingProceduresController,
        nominationTypeController: widget.nominationTypeController,
        hasBackupPlan: widget.hasBackupPlan,
        onHasBackupPlanChanged: widget.onHasBackupPlanChanged,
        isCarrezLaw: widget.isCarrezLaw,
        onIsCarrezLawChanged: widget.onIsCarrezLawChanged,
        selectedEnergyLabel: widget.selectedEnergyLabel,
        onEnergyLabelChanged: widget.onEnergyLabelChanged,
        selectedClimateLabel: widget.selectedClimateLabel,
        onClimateLabelChanged: widget.onClimateLabelChanged,
        energyCostMinMaxController: widget.energyCostMinMaxController,
        energyReferenceYearController: widget.energyReferenceYearController,
        selectedOrientation: widget.selectedOrientation,
        onOrientationChanged: widget.onOrientationChanged,
        showFloorField: widget.showFloorField,
        showRoomFields: widget.showRoomFields,
        showLandAreaField: widget.showLandAreaField,
      ),
      PropertyFormStepId.address: Form(
        key: widget.formKeyStep3,
        child: StepAddress(
          streetNumberController: widget.streetNumberController,
          streetController: widget.streetController,
          postalCodeController: widget.postalCodeController,
          cityController: widget.cityController,
          districtController: widget.districtController,
          countryController: widget.countryController,
          sectorController: widget.sectorController,
          publicTownController: widget.publicTownController,
          publicPostalCodeController: widget.publicPostalCodeController,
        ),
      ),
      PropertyFormStepId.rooms: StepRooms(
        rooms: widget.roomDetails,
        onRoomsChanged: widget.onRoomsChanged,
      ),
      PropertyFormStepId.photos: PropertyPhotosWidget(
        key: widget.photosWidgetKey,
        propertyId: widget.propertyId,
        initialPhotoUrls: widget.photoUrls,
        mediaDataSource: widget.mediaDataSource,
        onPhotosUploaded: (urls) {
          widget.onPhotosChanged([...widget.photoUrls, ...urls]);
        },
        onPhotoDeleted: (url) {
          final updated = List<String>.from(widget.photoUrls);
          updated.remove(url);
          widget.onPhotosChanged(updated);
        },
        onPhotosReordered: widget.onPhotosChanged,
      ),
    };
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

// ── Tab label ─────────────────────────────────────────────────────────────────

class _PropertyTabLabel extends StatelessWidget {
  final _PropertyTabSpec spec;

  const _PropertyTabLabel({required this.spec});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Tooltip(
      message: '${spec.title} — ${spec.subtitle}',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: spec.accentColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(7),
              ),
              child: Icon(spec.icon, size: 13, color: spec.accentColor),
            ),
            const SizedBox(width: 8),
            Text(
              spec.title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Section shell ─────────────────────────────────────────────────────────────

class _PropertySectionShell extends StatelessWidget {
  final _PropertyTabSpec spec;
  final Widget child;

  const _PropertySectionShell({required this.spec, required this.child});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(22),
              ),
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  spec.accentColor.withValues(alpha: 0.12),
                  colorScheme.surface,
                ],
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: spec.accentColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(spec.icon, size: 18, color: spec.accentColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        spec.title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        spec.subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(14),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
