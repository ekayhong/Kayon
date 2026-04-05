import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../domain/entities/property.dart';
import '../../../../shared/widgets/thousands_separator_formatter.dart';
import '../../../../shared/widgets/property_reference_badge.dart';
import '../../../contact/domain/entities/contact.dart';
import 'mobile_horizontal_choice_field.dart';
import 'property_reference_selectors.dart';

class StepGeneralInfo extends StatelessWidget {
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
  final bool isEditing;
  final String? selectedAgencyId;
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

  StepGeneralInfo({
    super.key,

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
    required this.isEditing,
    required this.selectedAgencyId,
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
  });

  final Map<_AdvancedSectionKey, GlobalKey> _sectionKeys = {
    _AdvancedSectionKey.identity: GlobalKey(),
    _AdvancedSectionKey.pricing: GlobalKey(),
    _AdvancedSectionKey.lifecycle: GlobalKey(),
    _AdvancedSectionKey.internal: GlobalKey(),
  };

  final Map<_AdvancedSectionKey, ExpansibleController> _sectionControllers = {
    _AdvancedSectionKey.identity: ExpansibleController(),
    _AdvancedSectionKey.pricing: ExpansibleController(),
    _AdvancedSectionKey.lifecycle: ExpansibleController(),
    _AdvancedSectionKey.internal: ExpansibleController(),
  };

  final GlobalKey _contactReferencesAreaKey = GlobalKey();
  final GlobalKey _contactPublicationAreaKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final propertyReference = propertyCodeController.text.trim();
    final identityProgress = _buildIdentityProgress(propertyReference);
    final pricingProgress = _buildPricingProgress();
    final lifecycleProgress = _buildLifecycleProgress();
    final internalProgress = _buildInternalProgress();
    final overallProgress = _combineProgress([
      identityProgress,
      pricingProgress,
      lifecycleProgress,
      internalProgress,
    ]);
    final consistencySummary = _buildConsistencySummary();
    final tenantFeeSubtitle = _buildFeePanelSubtitle(
      isAutomatic: autoCalculateTenantFees,
      isPercentageBased: percentageBasedCalculation,
      fields: [
        tenantPercentageRentController.text,
        tenantSelectionFeesController.text,
        leaseWritingFeesController.text,
        fileFeesController.text,
        inventoryFeesController.text,
        otherAgencyFeesController.text,
      ],
    );
    final landlordFeeSubtitle = _buildFeePanelSubtitle(
      isAutomatic: autoCalculateLandlordFees,
      isPercentageBased: landlordPercentageBasedCalculation,
      fields: [
        landlordPercentageRentController.text,
        landlordSelectionFeesController.text,
        landlordLeaseWritingFeesController.text,
        landlordFileFeesController.text,
        landlordInventoryFeesController.text,
        landlordOtherAgencyFeesController.text,
        landlordTotalFeesController.text,
      ],
    );
    final contactActorsProgress = _buildProgressBadgeText([
      ownerController.text,
      buyerContactController.text,
      salesOriginController.text,
      saleReasonController.text,
    ]);
    final contactReferencesProgress = _buildProgressBadgeText([
      ownerContactIdController.text,
      notaryContactIdController.text,
      syndicContactIdController.text,
    ]);
    final contactReferencesCoreProgress = contactReferencesProgress;
    final contactPublicationProgress = _buildProgressBadgeText([
      if (isSignboardDisplayed) '1',
      if (isWindowDisplayEnabled) '1',
    ], totalOverride: 2);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Détails avancés',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  'Les informations essentielles sont déjà saisies. Complétez ici les données métier, commerciales et internes uniquement si nécessaires.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                _buildOverallProgress(context, overallProgress),
                if (consistencySummary.all.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _buildConsistencyAlertCard(context, consistencySummary.all),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildAdvancedSection(
            context,
            sectionKey: _AdvancedSectionKey.identity,
            title: 'Identité et résumé',
            subtitle: 'Référence, titre, description et paramètres globaux.',
            icon: Icons.badge_outlined,
            initiallyExpanded: true,
            progress: identityProgress,
            alerts: consistencySummary.forSection(_AdvancedSectionKey.identity),
            children: [
              Text(
                'Reference bien',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: PropertyReferenceBadge(
                  reference: propertyReference.isNotEmpty
                      ? propertyReference
                      : 'Generee automatiquement',
                  icon: propertyReference.isNotEmpty
                      ? Icons.tag
                      : Icons.hourglass_top_rounded,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Visible des la creation et conservee en edition',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).hintColor,
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<PropertyType>(
                initialValue: selectedPropertyType,
                items: PropertyType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(_propertyTypeLabel(type)),
                  );
                }).toList(),
                onChanged: isEditing
                    ? null
                    : (value) {
                        if (value != null) onPropertyTypeChanged(value);
                      },
                decoration: const InputDecoration(
                  labelText: 'Type de bien',
                  border: OutlineInputBorder(),
                ),
              ),
              if (isEditing) ...[
                const SizedBox(height: 6),
                Text(
                  'Type de bien non modifiable en edition.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 12),
              _buildTransactionTypeSelector(context),
              if (isEditing) ...[
                const SizedBox(height: 6),
                Text(
                  'Transaction non modifiable en edition.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 12),
              DropdownButtonFormField<PropertyStatus>(
                initialValue: selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'Statut',
                  border: OutlineInputBorder(),
                ),
                items: PropertyStatus.values
                    .map(
                      (status) => DropdownMenuItem(
                        value: status,
                        child: Text(_statusLabel(status)),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    onStatusChanged(value);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Titre *',
                  border: OutlineInputBorder(),
                  hintText: 'Ex: Appartement 3 pièces avec vue',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Titre obligatoire'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                  hintText: 'Décrivez le bien...',
                ),
                maxLines: 4,
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildAdvancedSection(
            context,
            sectionKey: _AdvancedSectionKey.pricing,
            title: 'Tarification et conditions',
            subtitle:
                'Prix, fiscalité, honoraires et variantes par transaction.',
            icon: Icons.euro,
            initiallyExpanded: true,
            progress: pricingProgress,
            alerts: consistencySummary.forSection(_AdvancedSectionKey.pricing),
            children: [
              TextFormField(
                controller: priceController,
                decoration: InputDecoration(
                  labelText:
                      selectedTransactionType == TransactionType.sale ||
                          selectedTransactionType ==
                              TransactionType.lifeAnnuity ||
                          selectedTransactionType ==
                              TransactionType.bareOwnership ||
                          selectedTransactionType ==
                              TransactionType.usufructSale
                      ? 'Prix de vente *'
                      : 'Loyer mensuel *',
                  border: const OutlineInputBorder(),
                  hintText: '250 000',
                  suffixText:
                      '€${selectedTransactionType == TransactionType.rental ? '/mois' : ''}',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  ThousandsSeparatorInputFormatter(),
                ],
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Prix obligatoire' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: agencyFeesIncludedPriceController,
                decoration: const InputDecoration(
                  labelText: 'Prix FAI',
                  border: OutlineInputBorder(),
                  suffixText: 'EUR',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  ThousandsSeparatorInputFormatter(),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: monthlyChargesController,
                      decoration: const InputDecoration(
                        labelText: 'Charges mensuelles',
                        border: OutlineInputBorder(),
                        suffixText: 'EUR',
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        ThousandsSeparatorInputFormatter(),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: propertyTaxController,
                      decoration: const InputDecoration(
                        labelText: 'Taxe fonciere',
                        border: OutlineInputBorder(),
                        suffixText: 'EUR',
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        ThousandsSeparatorInputFormatter(),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              CommercialUserDropdown(
                label: 'Négociateur',
                agencyId: selectedAgencyId,
                controller: negotiatorUserIdController,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: housingTaxController,
                      decoration: const InputDecoration(
                        labelText: 'Taxe habitation',
                        border: OutlineInputBorder(),
                        suffixText: 'EUR',
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        ThousandsSeparatorInputFormatter(),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: agencyCommissionController,
                      decoration: const InputDecoration(
                        labelText: 'Commission agence',
                        border: OutlineInputBorder(),
                        suffixText: 'EUR',
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        ThousandsSeparatorInputFormatter(),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: averageAnnualChargesController,
                decoration: const InputDecoration(
                  labelText: 'Charges annuelles moyennes',
                  border: OutlineInputBorder(),
                  suffixText: 'EUR',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  ThousandsSeparatorInputFormatter(),
                ],
              ),
              if (selectedTransactionType == TransactionType.lifeAnnuity) ...[
                const SizedBox(height: 16),
                _buildLifeAnnuitySection(context),
              ],
              if (selectedTransactionType == TransactionType.bareOwnership) ...[
                const SizedBox(height: 16),
                _buildBareOwnershipSection(context),
              ],
              if (selectedTransactionType == TransactionType.usufructSale) ...[
                const SizedBox(height: 16),
                _buildUsufructSection(context),
              ],
              if (selectedTransactionType == TransactionType.rental) ...[
                const SizedBox(height: 16),
                _buildSubsectionHeader(context, 'Location et honoraires'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: securityDepositController,
                  decoration: const InputDecoration(
                    labelText: 'Depot de garantie',
                    border: OutlineInputBorder(),
                    suffixText: 'EUR',
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    ThousandsSeparatorInputFormatter(),
                  ],
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Zone tendue'),
                  value: zoneTendue,
                  onChanged: onZoneTendueChanged,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Interdiction de louer'),
                  value: interdictionLouer,
                  onChanged: onInterdictionLouerChanged,
                ),
                TextFormField(
                  controller: chargeDetailsController,
                  decoration: const InputDecoration(
                    labelText: 'Details des charges',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                _buildResponsivePair(
                  context,
                  left: _buildControllerDropdownField(
                    context: context,
                    controller: rentalTypeController,
                    label: 'Type de location',
                    options: const [
                      _SelectOption('nue', 'Location nue'),
                      _SelectOption('furnished', 'Location meublee'),
                      _SelectOption('seasonal', 'Saisonniere'),
                      _SelectOption('student', 'Etudiante'),
                      _SelectOption('mobility', 'Bail mobilite'),
                      _SelectOption('coliving', 'Colocation'),
                      _SelectOption('professional', 'Professionnelle'),
                    ],
                    helperText: 'Selectionnez le regime principal du bail.',
                  ),
                  right: _buildControllerDropdownField(
                    context: context,
                    controller: hotWaterTypeController,
                    label: 'Type eau chaude',
                    options: const [
                      _SelectOption(
                        'individual_electric',
                        'Individuelle electrique',
                      ),
                      _SelectOption('individual_gas', 'Individuelle gaz'),
                      _SelectOption('collective', 'Collective'),
                      _SelectOption('thermodynamic', 'Thermodynamique'),
                      _SelectOption('solar', 'Solaire'),
                    ],
                    helperText: 'Utilise pour les annonces et diagnostics.',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: beddingsCountController,
                        decoration: const InputDecoration(
                          labelText: 'Couchages',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: minOccupantsController,
                        decoration: const InputDecoration(
                          labelText: 'Occupants min',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: maxOccupantsController,
                        decoration: const InputDecoration(
                          labelText: 'Occupants max',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildCollapsibleFeeSection(
                  context,
                  title: 'Honoraires locataire',
                  subtitle: tenantFeeSubtitle,
                  children: [
                    _buildFeeModeCard(
                      context,
                      title: 'Configuration locataire',
                      isAutomatic: autoCalculateTenantFees,
                      isPercentageBased: percentageBasedCalculation,
                    ),
                    const SizedBox(height: 12),
                    _buildResponsivePair(
                      context,
                      left: TextFormField(
                        controller: tenantPercentageRentController,
                        decoration: const InputDecoration(
                          labelText: '% loyer',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                      right: TextFormField(
                        controller: tenantSelectionFeesController,
                        decoration: const InputDecoration(
                          labelText: 'Selection',
                          border: OutlineInputBorder(),
                          suffixText: 'EUR',
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          ThousandsSeparatorInputFormatter(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildResponsivePair(
                      context,
                      left: TextFormField(
                        controller: leaseWritingFeesController,
                        decoration: const InputDecoration(
                          labelText: 'Redaction bail',
                          border: OutlineInputBorder(),
                          suffixText: 'EUR',
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          ThousandsSeparatorInputFormatter(),
                        ],
                      ),
                      right: TextFormField(
                        controller: fileFeesController,
                        decoration: const InputDecoration(
                          labelText: 'Dossier',
                          border: OutlineInputBorder(),
                          suffixText: 'EUR',
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          ThousandsSeparatorInputFormatter(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildResponsivePair(
                      context,
                      left: TextFormField(
                        controller: inventoryFeesController,
                        decoration: const InputDecoration(
                          labelText: 'Etat des lieux',
                          border: OutlineInputBorder(),
                          suffixText: 'EUR',
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          ThousandsSeparatorInputFormatter(),
                        ],
                      ),
                      right: TextFormField(
                        controller: otherAgencyFeesController,
                        decoration: const InputDecoration(
                          labelText: 'Autres honoraires',
                          border: OutlineInputBorder(),
                          suffixText: 'EUR',
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          ThousandsSeparatorInputFormatter(),
                        ],
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Calcul auto honoraires locataire'),
                      value: autoCalculateTenantFees,
                      onChanged: onAutoCalculateTenantFeesChanged,
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Calcul locataire en pourcentage'),
                      value: percentageBasedCalculation,
                      onChanged: onPercentageBasedCalculationChanged,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildCollapsibleFeeSection(
                  context,
                  title: 'Honoraires proprietaire',
                  subtitle: landlordFeeSubtitle,
                  children: [
                    _buildFeeModeCard(
                      context,
                      title: 'Configuration proprietaire',
                      isAutomatic: autoCalculateLandlordFees,
                      isPercentageBased: landlordPercentageBasedCalculation,
                    ),
                    const SizedBox(height: 12),
                    _buildResponsivePair(
                      context,
                      left: TextFormField(
                        controller: landlordPercentageRentController,
                        decoration: const InputDecoration(
                          labelText: '% loyer',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                      right: TextFormField(
                        controller: landlordSelectionFeesController,
                        decoration: const InputDecoration(
                          labelText: 'Selection',
                          border: OutlineInputBorder(),
                          suffixText: 'EUR',
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          ThousandsSeparatorInputFormatter(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildResponsivePair(
                      context,
                      left: TextFormField(
                        controller: landlordLeaseWritingFeesController,
                        decoration: const InputDecoration(
                          labelText: 'Redaction bail',
                          border: OutlineInputBorder(),
                          suffixText: 'EUR',
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          ThousandsSeparatorInputFormatter(),
                        ],
                      ),
                      right: TextFormField(
                        controller: landlordFileFeesController,
                        decoration: const InputDecoration(
                          labelText: 'Dossier',
                          border: OutlineInputBorder(),
                          suffixText: 'EUR',
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          ThousandsSeparatorInputFormatter(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildResponsivePair(
                      context,
                      left: TextFormField(
                        controller: landlordInventoryFeesController,
                        decoration: const InputDecoration(
                          labelText: 'Etat des lieux',
                          border: OutlineInputBorder(),
                          suffixText: 'EUR',
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          ThousandsSeparatorInputFormatter(),
                        ],
                      ),
                      right: TextFormField(
                        controller: landlordOtherAgencyFeesController,
                        decoration: const InputDecoration(
                          labelText: 'Autres honoraires',
                          border: OutlineInputBorder(),
                          suffixText: 'EUR',
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          ThousandsSeparatorInputFormatter(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: landlordTotalFeesController,
                      decoration: const InputDecoration(
                        labelText: 'Total honoraires proprietaire',
                        border: OutlineInputBorder(),
                        suffixText: 'EUR',
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        ThousandsSeparatorInputFormatter(),
                      ],
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Calcul auto honoraires proprietaire'),
                      value: autoCalculateLandlordFees,
                      onChanged: onAutoCalculateLandlordFeesChanged,
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Calcul proprietaire en pourcentage'),
                      value: landlordPercentageBasedCalculation,
                      onChanged: onLandlordPercentageBasedCalculationChanged,
                    ),
                  ],
                ),
              ],
              if (selectedPropertyType == PropertyType.commercial) ...[
                const SizedBox(height: 16),
                _buildSubsectionHeader(context, 'Informations commerce'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: authorizedActivityController,
                  decoration: const InputDecoration(
                    labelText: 'Activite autorisee',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                _buildResponsivePair(
                  context,
                  left: _buildControllerDropdownField(
                    context: context,
                    controller: legalFormController,
                    label: 'Forme juridique',
                    options: const [
                      _SelectOption('ei', 'Entreprise individuelle'),
                      _SelectOption('micro', 'Micro-entreprise'),
                      _SelectOption('sarl', 'SARL'),
                      _SelectOption('sas', 'SAS'),
                      _SelectOption('sasu', 'SASU'),
                      _SelectOption('sci', 'SCI'),
                      _SelectOption('association', 'Association'),
                    ],
                    helperText: 'Statut du preneur sur le bail.',
                  ),
                  right: _buildControllerDropdownField(
                    context: context,
                    controller: leaseTypeController,
                    label: 'Type de bail',
                    options: const [
                      _SelectOption('commercial_369', 'Bail commercial 3/6/9'),
                      _SelectOption('professional', 'Bail professionnel'),
                      _SelectOption('derogatory', 'Bail derogatoire'),
                      _SelectOption('precarious', 'Convention precaire'),
                      _SelectOption('occupation', 'Convention occupation'),
                    ],
                    helperText: 'Cadre contractuel principal.',
                  ),
                ),
                const SizedBox(height: 12),
                _buildControllerDropdownField(
                  context: context,
                  controller: paymentFrequencyController,
                  label: 'Frequence de paiement',
                  options: const [
                    _SelectOption('monthly', 'Mensuelle'),
                    _SelectOption('quarterly', 'Trimestrielle'),
                    _SelectOption('semiannual', 'Semestrielle'),
                    _SelectOption('yearly', 'Annuelle'),
                  ],
                  helperText: 'Rythme de reglement prevu au bail.',
                ),
                const SizedBox(height: 12),
                _buildResponsivePair(
                  context,
                  left: _buildControllerDropdownField(
                    context: context,
                    controller: chargePeriodicityController,
                    label: 'Periodicite charges',
                    options: const [
                      _SelectOption('monthly', 'Mensuelle'),
                      _SelectOption('quarterly', 'Trimestrielle'),
                      _SelectOption('semiannual', 'Semestrielle'),
                      _SelectOption('yearly', 'Annuelle'),
                    ],
                    helperText: 'Frequence de regularisation des charges.',
                  ),
                  right: _buildControllerDropdownField(
                    context: context,
                    controller: rentPeriodicityController,
                    label: 'Periodicite loyer',
                    options: const [
                      _SelectOption('monthly', 'Mensuelle'),
                      _SelectOption('quarterly', 'Trimestrielle'),
                      _SelectOption('semiannual', 'Semestrielle'),
                      _SelectOption('yearly', 'Annuelle'),
                    ],
                    helperText: 'Frequence de paiement du loyer.',
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Taxe fonciere charge preneur'),
                  value: propertyTaxChargedToTenant,
                  onChanged: onPropertyTaxChargedToTenantChanged,
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          _buildAdvancedSection(
            context,
            sectionKey: _AdvancedSectionKey.lifecycle,
            title: 'Cycle de vie et mandat',
            subtitle: 'Nature du bien, dates clés et suivi du mandat.',
            icon: Icons.event_note,
            progress: lifecycleProgress,
            alerts: consistencySummary.forSection(
              _AdvancedSectionKey.lifecycle,
            ),
            children: [
              _buildControllerDropdownField(
                context: context,
                controller: propertyNatureController,
                label: 'Nature du bien',
                options: const [
                  _SelectOption('residential', 'Residentiel'),
                  _SelectOption('primary_residence', 'Residence principale'),
                  _SelectOption('secondary_residence', 'Residence secondaire'),
                  _SelectOption('investment', 'Investissement'),
                  _SelectOption('commercial', 'Commercial'),
                  _SelectOption('mixed_use', 'Mixte'),
                ],
                helperText: 'Positionnement du bien dans votre portefeuille.',
              ),
              const SizedBox(height: 16),
              _buildSubsectionHeader(context, 'Dates (format YYYY-MM-DD)'),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildDateField(
                      context,
                      controller: availableDateController,
                      label: 'Date disponibilite',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildDateField(
                      context,
                      controller: reducedFeesDateController,
                      label: 'Date reduction honoraires',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildDateField(
                      context,
                      controller: listedDateController,
                      label: 'Date entree',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildDateField(
                context,
                controller: soldDateController,
                label: 'Date sortie/vente',
              ),
              const SizedBox(height: 16),
              _buildSubsectionHeader(context, 'Mandat'),
              const SizedBox(height: 8),
              _buildResponsivePair(
                context,
                left: _buildControllerDropdownField(
                  context: context,
                  controller: mandateTypeController,
                  label: 'Type de mandat',
                  options: const [
                    _SelectOption('simple', 'Simple'),
                    _SelectOption('exclusive', 'Exclusif'),
                    _SelectOption('semi_exclusive', 'Semi-exclusif'),
                    _SelectOption('search', 'Recherche'),
                    _SelectOption('delegation', 'Delegation'),
                  ],
                  helperText: 'Definit le niveau d exclusivite commerciale.',
                ),
                right: TextFormField(
                  controller: mandateNumberController,
                  decoration: const InputDecoration(
                    labelText: 'Numero de mandat',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildDateField(
                      context,
                      controller: mandateStartDateController,
                      label: 'Debut mandat',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildDateField(
                      context,
                      controller: mandateEndDateController,
                      label: 'Fin mandat',
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildAdvancedSection(
            context,
            sectionKey: _AdvancedSectionKey.internal,
            title: 'Suivi interne et contacts',
            subtitle: 'Références privées, contacts et publication locale.',
            icon: Icons.manage_accounts_outlined,
            progress: internalProgress,
            alerts: consistencySummary.forSection(_AdvancedSectionKey.internal),
            children: [
              TextFormField(
                controller: internalCodeController,
                decoration: const InputDecoration(
                  labelText: 'Code interne',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              _buildResponsivePair(
                context,
                left: TextFormField(
                  controller: keyNumberController,
                  decoration: const InputDecoration(
                    labelText: 'Numero de cle',
                    border: OutlineInputBorder(),
                  ),
                ),
                right: TextFormField(
                  controller: landRegistryReferenceController,
                  decoration: const InputDecoration(
                    labelText: 'Reference cadastrale',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: lotNumberController,
                decoration: const InputDecoration(
                  labelText: 'Numero de lot',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: privateCommentController,
                decoration: const InputDecoration(
                  labelText: 'Commentaire prive',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              _buildSubsectionHeader(context, 'Contacts et references privees'),
              const SizedBox(height: 8),
              Text(
                'Associez ici les contacts clefs relies au bien et au mandat.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              _buildContactCard(
                context,
                title: 'Acteurs transaction',
                icon: Icons.people_outline,
                subtitle: 'Interlocuteurs en lien direct avec la transaction.',
                badgeText: contactActorsProgress,
                children: [
                  _buildResponsivePair(
                    context,
                    left: ContactReferenceDropdown(
                      label: 'Contact proprietaire',
                      agencyId: selectedAgencyId,
                      role: ContactRole.owner,
                      controller: ownerController,
                      helperText: 'Interlocuteur principal cote vendeur.',
                      onChanged: (contact) {
                        ownerDisplayNameController.text =
                            contact?.fullName ?? '';
                      },
                    ),
                    right: ContactReferenceDropdown(
                      label: 'Contact acquereur',
                      agencyId: selectedAgencyId,
                      role: ContactRole.buyer,
                      controller: buyerContactController,
                      helperText:
                          'A renseigner si un acquereur est deja identifie.',
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildControllerDropdownField(
                    context: context,
                    controller: salesOriginController,
                    label: 'Origine vente',
                    options: const [
                      _SelectOption('website', 'Site web'),
                      _SelectOption('portal', 'Portail immobilier'),
                      _SelectOption('walk_in', 'Passage agence'),
                      _SelectOption('referral', 'Recommandation'),
                      _SelectOption('signboard', 'Panneau'),
                      _SelectOption('farming', 'Prospection'),
                      _SelectOption('social_media', 'Reseaux sociaux'),
                    ],
                    helperText: 'Normalise la source d’acquisition du mandat.',
                  ),
                  const SizedBox(height: 12),
                  _buildControllerDropdownField(
                    context: context,
                    controller: saleReasonController,
                    label: 'Motif de vente',
                    options: const [
                      _SelectOption('project_change', 'Changement de projet'),
                      _SelectOption('relocation', 'Mutation / demenagement'),
                      _SelectOption('inheritance', 'Succession'),
                      _SelectOption('divorce', 'Separation / divorce'),
                      _SelectOption('financial', 'Besoin financier'),
                      _SelectOption(
                        'investment_exit',
                        'Sortie d’investissement',
                      ),
                      _SelectOption('retirement', 'Retraite / simplification'),
                    ],
                    helperText: 'Permet un reporting commercial plus fiable.',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildContactCard(
                context,
                title: 'References administratives',
                icon: Icons.assignment_ind_outlined,
                subtitle: 'Identifiants internes et interlocuteurs metier.',
                badgeText: contactReferencesProgress,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildInlineProgressChip(
                        context,
                        label: 'References',
                        value: contactReferencesCoreProgress,
                        onTap: () => _focusInternalContactArea(
                          _contactReferencesAreaKey,
                        ),
                      ),
                      _buildInlineProgressChip(
                        context,
                        label: 'Diffusion',
                        value: contactPublicationProgress,
                        onTap: () => _focusInternalContactArea(
                          _contactPublicationAreaKey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    key: _contactReferencesAreaKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildResponsivePair(
                          context,
                          left: ContactReferenceDropdown(
                            label: 'Reference proprietaire',
                            agencyId: selectedAgencyId,
                            role: ContactRole.owner,
                            controller: ownerContactIdController,
                            helperText:
                                'Reference CRM ou fiche source du proprietaire.',
                          ),
                          right: ContactReferenceDropdown(
                            label: 'Reference notaire',
                            agencyId: selectedAgencyId,
                            role: ContactRole.notary,
                            controller: notaryContactIdController,
                            helperText: 'Notaire rattache au dossier si connu.',
                          ),
                        ),
                        const SizedBox(height: 12),
                        ContactReferenceDropdown(
                          label: 'Reference syndic',
                          agencyId: selectedAgencyId,
                          role: ContactRole.propertyManager,
                          controller: syndicContactIdController,
                          helperText: 'Utile pour les lots en copropriete.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    key: _contactPublicationAreaKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Panneau affiche'),
                          value: isSignboardDisplayed,
                          onChanged: onIsSignboardDisplayedChanged,
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Affichage vitrine active'),
                          value: isWindowDisplayEnabled,
                          onChanged: onIsWindowDisplayEnabledChanged,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAdvancedSection(
    BuildContext context, {
    required _AdvancedSectionKey sectionKey,
    required String title,
    required IconData icon,
    required List<Widget> children,
    required _SectionProgress progress,
    required List<_SectionAlert> alerts,
    String? subtitle,
    bool initiallyExpanded = false,
  }) {
    final theme = Theme.of(context);

    return Container(
      key: _sectionKeys[sectionKey],
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.45)),
      ),
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          controller: _sectionControllers[sectionKey],
          initiallyExpanded: initiallyExpanded,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: Icon(icon),
          trailing: _buildSectionIndicators(context, progress, alerts.length),
          title: Text(title, style: theme.textTheme.titleMedium),
          subtitle: subtitle == null
              ? null
              : Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(subtitle, style: theme.textTheme.bodySmall),
                      if (alerts.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          '${alerts.length} point${alerts.length > 1 ? 's' : ''} à vérifier dans cette section',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          collapsedShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          children: children,
        ),
      ),
    );
  }

  Widget _buildSectionIndicators(
    BuildContext context,
    _SectionProgress progress,
    int alertCount,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (alertCount > 0) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '$alertCount',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.onErrorContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
        _buildProgressBadge(context, progress, alertCount: alertCount),
      ],
    );
  }

  Widget _buildProgressBadge(
    BuildContext context,
    _SectionProgress progress, {
    int alertCount = 0,
  }) {
    final theme = Theme.of(context);
    final ratio = progress.total == 0 ? 0.0 : progress.filled / progress.total;
    final isComplete = progress.filled >= progress.total;
    final bool isMostlyComplete = ratio >= 0.6;
    final Color backgroundColor;
    final Color foregroundColor;

    if (alertCount > 0) {
      backgroundColor = theme.colorScheme.errorContainer;
      foregroundColor = theme.colorScheme.onErrorContainer;
    } else if (isComplete) {
      backgroundColor = theme.colorScheme.primaryContainer;
      foregroundColor = theme.colorScheme.onPrimaryContainer;
    } else if (isMostlyComplete) {
      backgroundColor = theme.colorScheme.tertiaryContainer;
      foregroundColor = theme.colorScheme.onTertiaryContainer;
    } else {
      backgroundColor = theme.colorScheme.secondaryContainer;
      foregroundColor = theme.colorScheme.onSecondaryContainer;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '${progress.filled}/${progress.total}',
        style: theme.textTheme.labelMedium?.copyWith(
          color: foregroundColor,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildOverallProgress(
    BuildContext context,
    _SectionProgress progress,
  ) {
    final theme = Theme.of(context);
    final ratio = progress.total == 0 ? 0.0 : progress.filled / progress.total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Complétude du dossier',
                style: theme.textTheme.titleSmall,
              ),
            ),
            Text(
              '${(ratio * 100).round()}%',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio.clamp(0.0, 1.0),
            minHeight: 10,
            backgroundColor: theme.colorScheme.surface,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${progress.filled} champs renseignés sur ${progress.total}',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildConsistencyAlertCard(
    BuildContext context,
    List<_SectionAlert> alerts,
  ) {
    final theme = Theme.of(context);
    final groupedAlerts = <_AdvancedSectionKey, List<_SectionAlert>>{};
    for (final alert in alerts) {
      groupedAlerts.putIfAbsent(alert.section, () => []).add(alert);
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: theme.colorScheme.onErrorContainer,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Points à vérifier',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onErrorContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: groupedAlerts.entries.map((entry) {
              return ActionChip(
                avatar: const Icon(Icons.arrow_forward, size: 18),
                label: Text(
                  '${_sectionLabel(entry.key)} (${entry.value.length})',
                ),
                onPressed: () => _focusSection(entry.key),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          for (final alert in alerts)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                '• ${_sectionLabel(alert.section)}: ${alert.message}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onErrorContainer,
                ),
              ),
            ),
        ],
      ),
    );
  }

  _SectionProgress _buildIdentityProgress(String propertyReference) {
    return _SectionProgress(
      filled: _countFilledValues([
        propertyReference,
        selectedPropertyType,
        selectedTransactionType,
        selectedStatus,
        titleController.text,
        descriptionController.text,
      ]),
      total: 6,
    );
  }

  _SectionProgress _buildPricingProgress() {
    final values = <Object?>[
      priceController.text,
      agencyFeesIncludedPriceController.text,
      monthlyChargesController.text,
      propertyTaxController.text,
      housingTaxController.text,
      agencyCommissionController.text,
      averageAnnualChargesController.text,
      negotiatorUserIdController.text,
    ];

    if (selectedTransactionType == TransactionType.rental) {
      values.addAll([
        securityDepositController.text,
        chargeDetailsController.text,
        rentalAgencyFeesController.text,
        rentalDurationController.text,
        minRentController.text,
        maxRentController.text,
        rentalTypeController.text,
        hotWaterTypeController.text,
        beddingsCountController.text,
        minOccupantsController.text,
        maxOccupantsController.text,
        tenantPercentageRentController.text,
        tenantSelectionFeesController.text,
        leaseWritingFeesController.text,
        fileFeesController.text,
        inventoryFeesController.text,
        otherAgencyFeesController.text,
        landlordPercentageRentController.text,
        landlordSelectionFeesController.text,
        landlordLeaseWritingFeesController.text,
        landlordFileFeesController.text,
        landlordInventoryFeesController.text,
        landlordOtherAgencyFeesController.text,
        landlordTotalFeesController.text,
      ]);
    }

    if (selectedTransactionType == TransactionType.lifeAnnuity) {
      values.addAll([
        usufructTypeController.text,
        bouquetAmountController.text,
        monthlyAnnuityController.text,
        numberOfHeadsController.text,
        head1BirthDateController.text,
        head2BirthDateController.text,
        lifeAnnuityTypeController.text,
        annuityIndexationRuleController.text,
        annuityIndexReferenceController.text,
        annuityIndexPeriodicityController.text,
        reversibilityRateController.text,
        occupantChargesResponsibilityController.text,
        estimatedLifeExpectancyYearsController.text,
        referenceAgeController.text,
      ]);
    }

    if (selectedTransactionType == TransactionType.bareOwnership) {
      values.addAll([
        demembrementTypeController.text,
        usufructDurationYearsController.text,
        plannedUsufructEndDateController.text,
        usufructBeneficiaryContactIdController.text,
        bareOwnershipBeneficiaryContactIdController.text,
        usufructShareController.text,
        bareOwnershipShareController.text,
      ]);
    }

    if (selectedTransactionType == TransactionType.usufructSale) {
      values.addAll([
        usufructRightTypeController.text,
        usufructHolderBirthDateController.text,
        usufructEndDateController.text,
        usufructPercentageController.text,
        bareOwnershipPercentageController.text,
        fullOwnershipValueController.text,
        usufructValueController.text,
        bareOwnershipValueController.text,
        canRentProperty,
      ]);
    }

    if (selectedPropertyType == PropertyType.commercial) {
      values.addAll([
        authorizedActivityController.text,
        legalFormController.text,
        leaseTypeController.text,
        paymentFrequencyController.text,
        chargePeriodicityController.text,
        rentPeriodicityController.text,
      ]);
    }

    return _SectionProgress(
      filled: _countFilledValues(values),
      total: values.length,
    );
  }

  Widget _buildTransactionTypeSelector(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;
    final options = [
      const MobileHorizontalChoiceItem(
        value: TransactionType.sale,
        label: 'Vente',
        icon: Icons.sell,
      ),
      const MobileHorizontalChoiceItem(
        value: TransactionType.rental,
        label: 'Location',
        icon: Icons.key,
      ),
      const MobileHorizontalChoiceItem(
        value: TransactionType.lifeAnnuity,
        label: 'Viager',
        icon: Icons.timeline,
      ),
      const MobileHorizontalChoiceItem(
        value: TransactionType.bareOwnership,
        label: 'Nue-propriete',
        icon: Icons.account_balance,
      ),
      const MobileHorizontalChoiceItem(
        value: TransactionType.usufructSale,
        label: 'Usufruit',
        icon: Icons.account_balance_wallet,
      ),
    ];

    if (!isMobile) {
      return SegmentedButton<TransactionType>(
        segments: options
            .map(
              (option) => ButtonSegment<TransactionType>(
                value: option.value,
                label: Text(option.label),
                icon: Icon(option.icon),
              ),
            )
            .toList(growable: false),
        selected: {selectedTransactionType},
        onSelectionChanged: isEditing
            ? null
            : (Set<TransactionType> newSelection) {
                onTransactionTypeChanged(newSelection.first);
              },
      );
    }

    return IgnorePointer(
      ignoring: isEditing,
      child: Opacity(
        opacity: isEditing ? 0.6 : 1,
        child: MobileHorizontalChoiceField<TransactionType>(
          label: 'Transaction',
          options: options,
          value: selectedTransactionType,
          onChanged: onTransactionTypeChanged,
        ),
      ),
    );
  }

  _SectionProgress _buildLifecycleProgress() {
    final values = [
      propertyNatureController.text,
      availableDateController.text,
      reducedFeesDateController.text,
      listedDateController.text,
      soldDateController.text,
      mandateTypeController.text,
      mandateNumberController.text,
      mandateStartDateController.text,
      mandateEndDateController.text,
    ];

    return _SectionProgress(
      filled: _countFilledValues(values),
      total: values.length,
    );
  }

  _SectionProgress _buildInternalProgress() {
    final values = [
      internalCodeController.text,
      keyNumberController.text,
      landRegistryReferenceController.text,
      lotNumberController.text,
      privateCommentController.text,
      ownerController.text,
      buyerContactController.text,
      ownerContactIdController.text,
      notaryContactIdController.text,
      syndicContactIdController.text,
      salesOriginController.text,
      saleReasonController.text,
    ];

    return _SectionProgress(
      filled: _countFilledValues(values),
      total: values.length,
    );
  }

  _SectionProgress _combineProgress(List<_SectionProgress> progresses) {
    final filled = progresses.fold<int>(0, (sum, item) => sum + item.filled);
    final total = progresses.fold<int>(0, (sum, item) => sum + item.total);
    return _SectionProgress(filled: filled, total: total);
  }

  _SectionAlertSummary _buildConsistencySummary() {
    final scopedAlerts = <_SectionAlert>[];

    final minRent = _parseFormattedNumber(minRentController.text);
    final maxRent = _parseFormattedNumber(maxRentController.text);
    if (minRent != null && maxRent != null && minRent > maxRent) {
      scopedAlerts.add(
        const _SectionAlert(
          section: _AdvancedSectionKey.pricing,
          message: 'Le loyer minimum est supérieur au loyer maximum.',
        ),
      );
    }

    final mandateStart = _parseDateValue(mandateStartDateController.text);
    final mandateEnd = _parseDateValue(mandateEndDateController.text);
    if (mandateStart != null &&
        mandateEnd != null &&
        mandateEnd.isBefore(mandateStart)) {
      scopedAlerts.add(
        const _SectionAlert(
          section: _AdvancedSectionKey.lifecycle,
          message: 'La fin de mandat est antérieure au début de mandat.',
        ),
      );
    }

    final listedDate = _parseDateValue(listedDateController.text);
    final soldDate = _parseDateValue(soldDateController.text);
    if (listedDate != null &&
        soldDate != null &&
        soldDate.isBefore(listedDate)) {
      scopedAlerts.add(
        const _SectionAlert(
          section: _AdvancedSectionKey.lifecycle,
          message: 'La date de sortie/vente est antérieure à la date d’entrée.',
        ),
      );
    }

    final usufructPercentage = _parseFormattedNumber(
      usufructPercentageController.text,
    );
    final bareOwnershipPercentage = _parseFormattedNumber(
      bareOwnershipPercentageController.text,
    );
    if (usufructPercentage != null &&
        bareOwnershipPercentage != null &&
        (usufructPercentage + bareOwnershipPercentage - 100).abs() > 0.01) {
      scopedAlerts.add(
        const _SectionAlert(
          section: _AdvancedSectionKey.pricing,
          message: 'Usufruit + nue-propriété devraient totaliser 100%.',
        ),
      );
    }

    final numberOfHeads = int.tryParse(numberOfHeadsController.text.trim());
    if (numberOfHeads == 2 && head2BirthDateController.text.trim().isEmpty) {
      scopedAlerts.add(
        const _SectionAlert(
          section: _AdvancedSectionKey.pricing,
          message: 'Le second titulaire viager est manquant.',
        ),
      );
    }

    return _SectionAlertSummary(scopedAlerts);
  }

  Future<void> _focusSection(_AdvancedSectionKey section) async {
    final controller = _sectionControllers[section];
    final context = _sectionKeys[section]?.currentContext;

    controller?.expand();

    if (context != null) {
      await Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        alignment: 0.08,
      );
    }
  }

  Future<void> _focusInternalContactArea(GlobalKey areaKey) {
    _sectionControllers[_AdvancedSectionKey.internal]?.expand();

    final targetContext = areaKey.currentContext;
    if (targetContext != null) {
      return Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        alignment: 0.1,
      );
    }

    return Future.value();
  }

  int _countFilledValues(List<Object?> values) {
    return values.where((value) {
      if (value == null) {
        return false;
      }

      if (value is String) {
        return value.trim().isNotEmpty;
      }

      return true;
    }).length;
  }

  double? _parseFormattedNumber(String value) {
    final normalized = value.replaceAll(' ', '').replaceAll(',', '.').trim();
    if (normalized.isEmpty) {
      return null;
    }
    return double.tryParse(normalized);
  }

  DateTime? _parseDateValue(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    return DateTime.tryParse(trimmed);
  }

  String _buildFeePanelSubtitle({
    required bool isAutomatic,
    required bool isPercentageBased,
    required List<String> fields,
  }) {
    final filled = _countFilledValues(fields);
    final mode = isAutomatic ? 'Auto' : 'Manuel';
    final pricingMode = isPercentageBased ? '% loyer' : 'Montants fixes';
    if (filled == 0) {
      return '$mode • $pricingMode • A completer';
    }
    return '$mode • $pricingMode • $filled/${fields.length} renseignes';
  }

  Widget _buildSubsectionHeader(BuildContext context, String title) {
    return Text(title, style: Theme.of(context).textTheme.titleSmall);
  }

  Widget _buildResponsivePair(
    BuildContext context, {
    required Widget left,
    required Widget right,
    double breakpoint = 720,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < breakpoint) {
          return Column(children: [left, const SizedBox(height: 12), right]);
        }

        return Row(
          children: [
            Expanded(child: left),
            const SizedBox(width: 12),
            Expanded(child: right),
          ],
        );
      },
    );
  }

  Widget _buildCollapsibleFeeSection(
    BuildContext context, {
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 12),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          title: Text(title, style: theme.textTheme.titleSmall),
          subtitle: Text(subtitle, style: theme.textTheme.bodySmall),
          children: children,
        ),
      ),
    );
  }

  Widget _buildContactCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required String subtitle,
    required List<Widget> children,
    String? badgeText,
  }) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
              if (badgeText != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badgeText,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: theme.textTheme.bodySmall),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildFeeModeCard(
    BuildContext context, {
    required String title,
    required bool isAutomatic,
    required bool isPercentageBased,
  }) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(
          alpha: 0.45,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: Icon(
                  isAutomatic ? Icons.auto_awesome : Icons.tune,
                  size: 16,
                ),
                label: Text(
                  isAutomatic ? 'Calcul automatique' : 'Saisie manuelle',
                ),
              ),
              Chip(
                avatar: Icon(
                  isPercentageBased
                      ? Icons.percent_outlined
                      : Icons.payments_outlined,
                  size: 16,
                ),
                label: Text(
                  isPercentageBased ? 'Base % loyer' : 'Montants fixes',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _buildProgressBadgeText(List<String> fields, {int? totalOverride}) {
    final filled = _countFilledValues(fields);
    final total = totalOverride ?? fields.length;
    return '$filled/$total';
  }

  Widget _buildInlineProgressChip(
    BuildContext context, {
    required String label,
    required String value,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: theme.colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '$label: $value',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSecondaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  String _sectionLabel(_AdvancedSectionKey section) {
    switch (section) {
      case _AdvancedSectionKey.identity:
        return 'Identité';
      case _AdvancedSectionKey.pricing:
        return 'Tarification';
      case _AdvancedSectionKey.lifecycle:
        return 'Mandat et dates';
      case _AdvancedSectionKey.internal:
        return 'Suivi interne';
    }
  }

  String _propertyTypeLabel(PropertyType type) {
    switch (type) {
      case PropertyType.apartment:
        return 'Appartement';
      case PropertyType.house:
        return 'Maison';
      case PropertyType.land:
        return 'Terrain';
      case PropertyType.commercial:
        return 'Commerce';
      case PropertyType.parking:
        return 'Parking';
      case PropertyType.building:
        return 'Immeuble';
      case PropertyType.office:
        return 'Bureau';
      case PropertyType.other:
        return 'Autre';
    }
  }

  String _statusLabel(PropertyStatus status) {
    switch (status) {
      case PropertyStatus.available:
        return 'Disponible';
      case PropertyStatus.underOffer:
        return 'Sous offre';
      case PropertyStatus.sold:
        return 'Vendu';
      case PropertyStatus.rented:
        return 'Loue';
      case PropertyStatus.archived:
        return 'Archive';
      case PropertyStatus.withdrawn:
        return 'Retire';
    }
  }

  Widget _buildLifeAnnuitySection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(
          'Parametres viager',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _dropdownValue(
                  numberOfHeadsController.text,
                  const ['1', '2'],
                ),
                decoration: const InputDecoration(
                  labelText: 'Nombre de tetes',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: '1', child: Text('1')),
                  DropdownMenuItem(value: '2', child: Text('2')),
                ],
                onChanged: (value) =>
                    numberOfHeadsController.text = value ?? '',
                validator: (value) {
                  if (selectedTransactionType == TransactionType.lifeAnnuity &&
                      (value == null || value.isEmpty)) {
                    return 'Champ obligatoire';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _dropdownValue(
                  lifeAnnuityTypeController.text,
                  const ['Occupied', 'Free', 'TermSale'],
                ),
                decoration: const InputDecoration(
                  labelText: 'Type de viager',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'Occupied', child: Text('Occupe')),
                  DropdownMenuItem(value: 'Free', child: Text('Libre')),
                  DropdownMenuItem(
                    value: 'TermSale',
                    child: Text('Vente a terme'),
                  ),
                ],
                onChanged: (value) =>
                    lifeAnnuityTypeController.text = value ?? '',
                validator: (value) {
                  if (selectedTransactionType == TransactionType.lifeAnnuity &&
                      (value == null || value.isEmpty)) {
                    return 'Champ obligatoire';
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildDateField(
                context,
                controller: head1BirthDateController,
                label: 'Naissance tete 1',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildDateField(
                context,
                controller: head2BirthDateController,
                label: 'Naissance tete 2',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: bouquetAmountController,
                decoration: const InputDecoration(
                  labelText: 'Bouquet',
                  border: OutlineInputBorder(),
                  suffixText: 'EUR',
                ),
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: monthlyAnnuityController,
                decoration: const InputDecoration(
                  labelText: 'Rente mensuelle',
                  border: OutlineInputBorder(),
                  suffixText: 'EUR',
                ),
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: annuityIndexationRuleController,
          decoration: const InputDecoration(
            labelText: 'Regle d indexation',
            border: OutlineInputBorder(),
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Rente indexee'),
          value: isAnnuityIndexed,
          onChanged: onIsAnnuityIndexedChanged,
        ),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: annuityIndexReferenceController,
                decoration: const InputDecoration(
                  labelText: 'Indice de reference',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _dropdownValue(
                  annuityIndexPeriodicityController.text,
                  const ['Monthly', 'Quarterly', 'Yearly'],
                ),
                decoration: const InputDecoration(
                  labelText: 'Periodicite indexation',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'Monthly', child: Text('Mensuelle')),
                  DropdownMenuItem(
                    value: 'Quarterly',
                    child: Text('Trimestrielle'),
                  ),
                  DropdownMenuItem(value: 'Yearly', child: Text('Annuelle')),
                ],
                onChanged: (value) =>
                    annuityIndexPeriodicityController.text = value ?? '',
                validator: (value) {
                  if (selectedTransactionType == TransactionType.lifeAnnuity &&
                      isAnnuityIndexed &&
                      (value == null || value.isEmpty)) {
                    return 'Champ obligatoire';
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Rente reversible'),
          value: isAnnuityReversible,
          onChanged: onIsAnnuityReversibleChanged,
        ),
        TextFormField(
          controller: reversibilityRateController,
          decoration: const InputDecoration(
            labelText: 'Taux de reversibilite (%)',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _dropdownValue(
            occupantChargesResponsibilityController.text,
            const ['Seller', 'Buyer', 'Shared'],
          ),
          decoration: const InputDecoration(
            labelText: 'Repartition des charges',
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(value: 'Seller', child: Text('Vendeur')),
            DropdownMenuItem(value: 'Buyer', child: Text('Acquereur')),
            DropdownMenuItem(value: 'Shared', child: Text('Partage')),
          ],
          onChanged: (value) =>
              occupantChargesResponsibilityController.text = value ?? '',
          validator: (value) {
            if (selectedTransactionType == TransactionType.lifeAnnuity &&
                (value == null || value.isEmpty)) {
              return 'Champ obligatoire';
            }
            return null;
          },
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: estimatedLifeExpectancyYearsController,
                decoration: const InputDecoration(
                  labelText: 'Esperance de vie (ans)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: referenceAgeController,
                decoration: const InputDecoration(
                  labelText: 'Age de reference',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBareOwnershipSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(
          'Parametres nue-propriete',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _dropdownValue(demembrementTypeController.text, const [
            'TemporaryBareOwnership',
            'LifeLinked',
            'FullOwnership',
          ]),
          decoration: const InputDecoration(
            labelText: 'Type de demembrement',
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(
              value: 'TemporaryBareOwnership',
              child: Text('Nue-propriete temporaire'),
            ),
            DropdownMenuItem(value: 'LifeLinked', child: Text('Lie a la vie')),
            DropdownMenuItem(
              value: 'FullOwnership',
              child: Text('Pleine propriete'),
            ),
          ],
          onChanged: (value) => demembrementTypeController.text = value ?? '',
          validator: (value) {
            if (selectedTransactionType == TransactionType.bareOwnership &&
                (value == null || value.isEmpty)) {
              return 'Champ obligatoire';
            }
            return null;
          },
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: usufructDurationYearsController,
                decoration: const InputDecoration(
                  labelText: 'Duree usufruit (ans)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildDateField(
                context,
                controller: plannedUsufructEndDateController,
                label: 'Date fin usufruit',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: usufructBeneficiaryContactIdController,
                decoration: const InputDecoration(
                  labelText: 'Beneficiaire usufruit (contact)',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: bareOwnershipBeneficiaryContactIdController,
                decoration: const InputDecoration(
                  labelText: 'Beneficiaire nue-propriete (contact)',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: usufructShareController,
                decoration: const InputDecoration(
                  labelText: 'Part usufruit (%)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: bareOwnershipShareController,
                decoration: const InputDecoration(
                  labelText: 'Part nue-propriete (%)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildUsufructSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(
          'Parametres usufruit',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _dropdownValue(usufructTypeController.text, const [
            'Life',
            'FixedTerm',
          ]),
          decoration: const InputDecoration(
            labelText: 'Type usufruit',
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(value: 'Life', child: Text('Viager')),
            DropdownMenuItem(value: 'FixedTerm', child: Text('Temporaire')),
          ],
          onChanged: (value) => usufructTypeController.text = value ?? '',
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Utiliser bareme automatique'),
          value: useAutomaticBareme,
          onChanged: onUseAutomaticBaremeChanged,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildDateField(
                context,
                controller: usufructHolderBirthDateController,
                label: 'Naissance usufruitier',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildDateField(
                context,
                controller: usufructEndDateController,
                label: 'Date fin usufruit',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: usufructPercentageController,
                decoration: const InputDecoration(
                  labelText: 'Usufruit (%)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: bareOwnershipPercentageController,
                decoration: const InputDecoration(
                  labelText: 'Nue-propriete (%)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: fullOwnershipValueController,
                decoration: const InputDecoration(
                  labelText: 'Valeur pleine propriete',
                  border: OutlineInputBorder(),
                  suffixText: 'EUR',
                ),
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: usufructValueController,
                decoration: const InputDecoration(
                  labelText: 'Valeur usufruit',
                  border: OutlineInputBorder(),
                  suffixText: 'EUR',
                ),
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: bareOwnershipValueController,
          decoration: const InputDecoration(
            labelText: 'Valeur nue-propriete',
            border: OutlineInputBorder(),
            suffixText: 'EUR',
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _dropdownValue(usufructRightTypeController.text, const [
            'Usufruct',
            'RightOfUseAndHabitation',
          ]),
          decoration: const InputDecoration(
            labelText: 'Type de droit',
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(
              value: 'Usufruct',
              child: Text('Usufruit complet'),
            ),
            DropdownMenuItem(
              value: 'RightOfUseAndHabitation',
              child: Text('Droit d usage/habitation'),
            ),
          ],
          onChanged: (value) => usufructRightTypeController.text = value ?? '',
          validator: (value) {
            if (selectedTransactionType == TransactionType.usufructSale &&
                (value == null || value.isEmpty)) {
              return 'Champ obligatoire';
            }
            return null;
          },
        ),
        DropdownButtonFormField<bool>(
          initialValue: canRentProperty,
          decoration: const InputDecoration(
            labelText: 'Autorisation de mise en location',
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(value: true, child: Text('Oui')),
            DropdownMenuItem(value: false, child: Text('Non')),
          ],
          onChanged: onCanRentPropertyChanged,
          validator: (value) {
            if (selectedTransactionType == TransactionType.usufructSale &&
                value == null) {
              return 'Champ obligatoire';
            }
            return null;
          },
        ),
      ],
    );
  }

  String? _dropdownValue(String value, List<String> options) {
    final normalized = value.trim();
    if (normalized.isEmpty) return null;
    return options.contains(normalized) ? normalized : null;
  }

  Widget _buildControllerDropdownField({
    required BuildContext context,
    required TextEditingController controller,
    required String label,
    required List<_SelectOption> options,
    String? helperText,
  }) {
    final isMobile = MediaQuery.of(context).size.width < 700;
    final currentValue = controller.text.trim();
    final availableOptions = _withCurrentOption(options, currentValue);
    final initialValue =
        availableOptions.any((option) => option.value == currentValue)
        ? currentValue
        : null;

    if (isMobile) {
      return MobileHorizontalChoiceField<String>(
        label: label,
        helperText: helperText,
        options: availableOptions
            .map(
              (option) => MobileHorizontalChoiceItem<String>(
                value: option.value,
                label: option.label,
              ),
            )
            .toList(growable: false),
        value: initialValue,
        onChanged: (value) => controller.text = value,
      );
    }

    return DropdownButtonFormField<String>(
      initialValue: initialValue,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        border: const OutlineInputBorder(),
      ),
      items: [
        for (final option in availableOptions)
          DropdownMenuItem<String>(
            value: option.value,
            child: Text(option.label, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (value) => controller.text = value ?? '',
    );
  }

  List<_SelectOption> _withCurrentOption(
    List<_SelectOption> options,
    String currentValue,
  ) {
    if (currentValue.isEmpty ||
        options.any((option) => option.value == currentValue)) {
      return options;
    }

    return [
      ...options,
      _SelectOption(currentValue, 'Valeur actuelle: $currentValue'),
    ];
  }

  Widget _buildDateField(
    BuildContext context, {
    required TextEditingController controller,
    required String label,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      decoration: InputDecoration(
        labelText: '$label (YYYY-MM-DD)',
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          icon: const Icon(Icons.calendar_today),
          onPressed: () => _pickDate(context, controller),
        ),
      ),
      onTap: () => _pickDate(context, controller),
    );
  }

  Future<void> _pickDate(
    BuildContext context,
    TextEditingController controller,
  ) async {
    final initialDate =
        DateTime.tryParse(controller.text.trim()) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      controller.text = picked.toIso8601String().split('T').first;
    }
  }
}

class _SectionProgress {
  const _SectionProgress({required this.filled, required this.total});

  final int filled;
  final int total;
}

enum _AdvancedSectionKey { identity, pricing, lifecycle, internal }

class _SectionAlert {
  const _SectionAlert({required this.section, required this.message});

  final _AdvancedSectionKey section;
  final String message;
}

class _SectionAlertSummary {
  const _SectionAlertSummary(this.all);

  final List<_SectionAlert> all;

  List<_SectionAlert> forSection(_AdvancedSectionKey section) {
    return all.where((alert) => alert.section == section).toList();
  }
}

class _SelectOption {
  const _SelectOption(this.value, this.label);

  final String value;
  final String label;
}
