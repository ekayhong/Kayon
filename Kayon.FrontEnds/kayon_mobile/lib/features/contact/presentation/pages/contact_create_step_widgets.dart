import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../shared/widgets/property_link_section.dart';
import '../../../transaction/presentation/widgets/transaction_create_drawer.dart';
import '../../domain/entities/contact.dart';
import '../providers/contact_providers.dart';
import '../../../../shared/widgets/thousands_separator_formatter.dart';

// Placeholder for StepProfile
class StepProfile extends StatelessWidget {
  final List<ContactRole> selectedRoles;
  final BuyerProfile? buyerProfile;
  final ValueChanged<BuyerProfile?> onBuyerProfileChanged;
  final TenantProfile? tenantProfile;
  final ValueChanged<TenantProfile?> onTenantProfileChanged;
  final OwnerProfile? ownerProfile;
  final ValueChanged<OwnerProfile?> onOwnerProfileChanged;

  const StepProfile({
    required this.selectedRoles,
    required this.buyerProfile,
    required this.onBuyerProfileChanged,
    required this.tenantProfile,
    required this.onTenantProfileChanged,
    required this.ownerProfile,
    required this.onOwnerProfileChanged,
    super.key,
  });

  String _formatNumber(double? value) {
    if (value == null) return '';
    final formatter = NumberFormat('#,###', 'fr_FR');
    return formatter.format(value.toInt());
  }

  double? _parseNumber(String value) {
    if (value.isEmpty) return null;
    final cleaned = value.replaceAll(RegExp(r'[^0-9]'), '');
    return double.tryParse(cleaned);
  }

  int? _parseInt(String value) {
    final parsed = _parseNumber(value);
    return parsed?.toInt();
  }

  List<String> _parseCsv(String value) {
    if (value.trim().isEmpty) return const [];
    return value
        .split(',')
        .map((entry) => entry.trim())
        .where((entry) => entry.isNotEmpty)
        .toList();
  }

  String _joinCsv(List<String>? values) {
    if (values == null || values.isEmpty) return '';
    return values.join(', ');
  }

  BuyerProfile _copyBuyerProfile({
    List<String>? transactionTypesWanted,
    bool? strictTransactionType,
    bool? strictPropertyType,
    bool? strictBudget,
    bool? strictSurface,
    bool? strictRooms,
    bool? strictBedrooms,
    bool? strictFeatures,
    bool? strictGeoLocation,
    bool? strictBudgetMin,
    bool? strictBudgetMax,
    bool? strictPreferredNeighborhoods,
    bool? strictPreferredCities,
    bool? strictPreferredPostalCodes,
    bool? strictMinRooms,
    bool? strictMaxRooms,
    bool? strictMinBedrooms,
    bool? strictMaxBedrooms,
    bool? strictMinLivingArea,
    bool? strictMaxLivingArea,
    bool? strictParkingRequired,
    bool? strictTerraceRequired,
    bool? strictGardenRequired,
    double? budgetMin,
    double? budgetMax,
    String? financingStatus,
    String? purchaseHorizon,
    List<String>? propertyTypesWanted,
    List<String>? preferredNeighborhoods,
    List<String>? preferredCities,
    List<String>? preferredPostalCodes,
    String? renovationTolerance,
    int? minRooms,
    int? maxRooms,
    int? minBedrooms,
    int? maxBedrooms,
    double? minLivingArea,
    double? maxLivingArea,
    bool? parkingRequired,
    bool? terraceRequired,
    bool? gardenRequired,
  }) {
    final current = buyerProfile;
    return BuyerProfile(
      transactionTypesWanted:
          transactionTypesWanted ?? current?.transactionTypesWanted ?? const [],
      strictTransactionType:
          strictTransactionType ?? current?.strictTransactionType ?? false,
      strictPropertyType:
          strictPropertyType ?? current?.strictPropertyType ?? false,
      strictBudget: strictBudget ?? current?.strictBudget ?? false,
      strictSurface: strictSurface ?? current?.strictSurface ?? false,
      strictRooms: strictRooms ?? current?.strictRooms ?? false,
      strictBedrooms: strictBedrooms ?? current?.strictBedrooms ?? false,
      strictFeatures: strictFeatures ?? current?.strictFeatures ?? false,
      strictGeoLocation:
          strictGeoLocation ?? current?.strictGeoLocation ?? true,
      strictBudgetMin: strictBudgetMin ?? current?.strictBudgetMin ?? false,
      strictBudgetMax: strictBudgetMax ?? current?.strictBudgetMax ?? false,
      strictPreferredNeighborhoods:
          strictPreferredNeighborhoods ??
          current?.strictPreferredNeighborhoods ??
          true,
      strictPreferredCities:
          strictPreferredCities ?? current?.strictPreferredCities ?? true,
      strictPreferredPostalCodes:
          strictPreferredPostalCodes ??
          current?.strictPreferredPostalCodes ??
          true,
      strictMinRooms: strictMinRooms ?? current?.strictMinRooms ?? false,
      strictMaxRooms: strictMaxRooms ?? current?.strictMaxRooms ?? false,
      strictMinBedrooms:
          strictMinBedrooms ?? current?.strictMinBedrooms ?? false,
      strictMaxBedrooms:
          strictMaxBedrooms ?? current?.strictMaxBedrooms ?? false,
      strictMinLivingArea:
          strictMinLivingArea ?? current?.strictMinLivingArea ?? false,
      strictMaxLivingArea:
          strictMaxLivingArea ?? current?.strictMaxLivingArea ?? false,
      strictParkingRequired:
          strictParkingRequired ?? current?.strictParkingRequired ?? false,
      strictTerraceRequired:
          strictTerraceRequired ?? current?.strictTerraceRequired ?? false,
      strictGardenRequired:
          strictGardenRequired ?? current?.strictGardenRequired ?? false,
      budgetMin: budgetMin ?? current?.budgetMin,
      budgetMax: budgetMax ?? current?.budgetMax,
      financingStatus: financingStatus ?? current?.financingStatus,
      purchaseHorizon: purchaseHorizon ?? current?.purchaseHorizon,
      propertyTypesWanted:
          propertyTypesWanted ?? current?.propertyTypesWanted ?? const [],
      preferredNeighborhoods:
          preferredNeighborhoods ?? current?.preferredNeighborhoods ?? const [],
      preferredCities: preferredCities ?? current?.preferredCities ?? const [],
      preferredPostalCodes:
          preferredPostalCodes ?? current?.preferredPostalCodes ?? const [],
      renovationTolerance: renovationTolerance ?? current?.renovationTolerance,
      minRooms: minRooms ?? current?.minRooms,
      maxRooms: maxRooms ?? current?.maxRooms,
      minBedrooms: minBedrooms ?? current?.minBedrooms,
      maxBedrooms: maxBedrooms ?? current?.maxBedrooms,
      minLivingArea: minLivingArea ?? current?.minLivingArea,
      maxLivingArea: maxLivingArea ?? current?.maxLivingArea,
      parkingRequired: parkingRequired ?? current?.parkingRequired,
      terraceRequired: terraceRequired ?? current?.terraceRequired,
      gardenRequired: gardenRequired ?? current?.gardenRequired,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isBuyer = selectedRoles.contains(ContactRole.buyer);
    final isTenant = selectedRoles.contains(ContactRole.tenant);
    final isOwner = selectedRoles.contains(ContactRole.owner);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isBuyer) ...[
            const SizedBox(height: 16),
            Text(
              'Profil Acheteur',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Mode strict par critere',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Geolocalisation stricte'),
              value: buyerProfile?.strictGeoLocation ?? true,
              onChanged: (value) => onBuyerProfileChanged(
                _copyBuyerProfile(strictGeoLocation: value),
              ),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Transaction stricte'),
              value: buyerProfile?.strictTransactionType ?? false,
              onChanged: (value) => onBuyerProfileChanged(
                _copyBuyerProfile(strictTransactionType: value),
              ),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Type de bien strict'),
              value: buyerProfile?.strictPropertyType ?? false,
              onChanged: (value) => onBuyerProfileChanged(
                _copyBuyerProfile(strictPropertyType: value),
              ),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Budget strict'),
              value: buyerProfile?.strictBudget ?? false,
              onChanged: (value) =>
                  onBuyerProfileChanged(_copyBuyerProfile(strictBudget: value)),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Surface stricte'),
              value: buyerProfile?.strictSurface ?? false,
              onChanged: (value) => onBuyerProfileChanged(
                _copyBuyerProfile(strictSurface: value),
              ),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Pieces strictes'),
              value: buyerProfile?.strictRooms ?? false,
              onChanged: (value) =>
                  onBuyerProfileChanged(_copyBuyerProfile(strictRooms: value)),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Chambres strictes'),
              value: buyerProfile?.strictBedrooms ?? false,
              onChanged: (value) => onBuyerProfileChanged(
                _copyBuyerProfile(strictBedrooms: value),
              ),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Equipements stricts'),
              value: buyerProfile?.strictFeatures ?? false,
              onChanged: (value) => onBuyerProfileChanged(
                _copyBuyerProfile(strictFeatures: value),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: _joinCsv(buyerProfile?.transactionTypesWanted),
              decoration: const InputDecoration(
                labelText: 'Transactions recherchées',
                hintText: 'Sale, Rental',
              ),
              onChanged: (val) => onBuyerProfileChanged(
                _copyBuyerProfile(transactionTypesWanted: _parseCsv(val)),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: _formatNumber(buyerProfile?.budgetMin),
              decoration: const InputDecoration(
                labelText: 'Budget min',
                suffixText: '€',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                ThousandsSeparatorInputFormatter(),
              ],
              onChanged: (val) => onBuyerProfileChanged(
                _copyBuyerProfile(budgetMin: _parseNumber(val)),
              ),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Budget min strict'),
              value: buyerProfile?.strictBudgetMin ?? false,
              onChanged: (value) => onBuyerProfileChanged(
                _copyBuyerProfile(strictBudgetMin: value),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: _formatNumber(buyerProfile?.budgetMax),
              decoration: const InputDecoration(
                labelText: 'Budget max',
                suffixText: '€',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                ThousandsSeparatorInputFormatter(),
              ],
              onChanged: (val) => onBuyerProfileChanged(
                _copyBuyerProfile(budgetMax: _parseNumber(val)),
              ),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Budget max strict'),
              value: buyerProfile?.strictBudgetMax ?? false,
              onChanged: (value) => onBuyerProfileChanged(
                _copyBuyerProfile(strictBudgetMax: value),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: buyerProfile?.financingStatus ?? '',
              decoration: const InputDecoration(
                labelText: 'Statut de financement',
              ),
              onChanged: (val) => onBuyerProfileChanged(
                _copyBuyerProfile(financingStatus: val),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: buyerProfile?.purchaseHorizon ?? '',
              decoration: const InputDecoration(labelText: 'Horizon d\'achat'),
              onChanged: (val) => onBuyerProfileChanged(
                _copyBuyerProfile(purchaseHorizon: val),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: _joinCsv(buyerProfile?.propertyTypesWanted),
              decoration: const InputDecoration(
                labelText: 'Types de biens recherchés',
                hintText: 'Apartment, House',
              ),
              onChanged: (val) => onBuyerProfileChanged(
                _copyBuyerProfile(propertyTypesWanted: _parseCsv(val)),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: _joinCsv(buyerProfile?.preferredNeighborhoods),
              decoration: const InputDecoration(
                labelText: 'Quartiers préférés',
              ),
              onChanged: (val) => onBuyerProfileChanged(
                _copyBuyerProfile(preferredNeighborhoods: _parseCsv(val)),
              ),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Quartiers stricts'),
              value: buyerProfile?.strictPreferredNeighborhoods ?? true,
              onChanged: (value) => onBuyerProfileChanged(
                _copyBuyerProfile(strictPreferredNeighborhoods: value),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: _joinCsv(buyerProfile?.preferredCities),
              decoration: const InputDecoration(labelText: 'Villes préférées'),
              onChanged: (val) => onBuyerProfileChanged(
                _copyBuyerProfile(preferredCities: _parseCsv(val)),
              ),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Villes strictes'),
              value: buyerProfile?.strictPreferredCities ?? true,
              onChanged: (value) => onBuyerProfileChanged(
                _copyBuyerProfile(strictPreferredCities: value),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: _joinCsv(buyerProfile?.preferredPostalCodes),
              decoration: const InputDecoration(
                labelText: 'Codes postaux préférés',
              ),
              onChanged: (val) => onBuyerProfileChanged(
                _copyBuyerProfile(preferredPostalCodes: _parseCsv(val)),
              ),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Codes postaux stricts'),
              value: buyerProfile?.strictPreferredPostalCodes ?? true,
              onChanged: (value) => onBuyerProfileChanged(
                _copyBuyerProfile(strictPreferredPostalCodes: value),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: buyerProfile?.renovationTolerance ?? '',
              decoration: const InputDecoration(
                labelText: 'Tolérance aux travaux',
              ),
              onChanged: (val) => onBuyerProfileChanged(
                _copyBuyerProfile(renovationTolerance: val),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: buyerProfile?.minRooms?.toString() ?? '',
                    decoration: const InputDecoration(labelText: 'Pièces min'),
                    keyboardType: TextInputType.number,
                    onChanged: (val) => onBuyerProfileChanged(
                      _copyBuyerProfile(minRooms: _parseInt(val)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    initialValue: buyerProfile?.maxRooms?.toString() ?? '',
                    decoration: const InputDecoration(labelText: 'Pièces max'),
                    keyboardType: TextInputType.number,
                    onChanged: (val) => onBuyerProfileChanged(
                      _copyBuyerProfile(maxRooms: _parseInt(val)),
                    ),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Pièces min strict'),
                    value: buyerProfile?.strictMinRooms ?? false,
                    onChanged: (value) => onBuyerProfileChanged(
                      _copyBuyerProfile(strictMinRooms: value),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Pièces max strict'),
                    value: buyerProfile?.strictMaxRooms ?? false,
                    onChanged: (value) => onBuyerProfileChanged(
                      _copyBuyerProfile(strictMaxRooms: value),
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
                    initialValue: buyerProfile?.minBedrooms?.toString() ?? '',
                    decoration: const InputDecoration(
                      labelText: 'Chambres min',
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (val) => onBuyerProfileChanged(
                      _copyBuyerProfile(minBedrooms: _parseInt(val)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    initialValue: buyerProfile?.maxBedrooms?.toString() ?? '',
                    decoration: const InputDecoration(
                      labelText: 'Chambres max',
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (val) => onBuyerProfileChanged(
                      _copyBuyerProfile(maxBedrooms: _parseInt(val)),
                    ),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Chambres min strict'),
                    value: buyerProfile?.strictMinBedrooms ?? false,
                    onChanged: (value) => onBuyerProfileChanged(
                      _copyBuyerProfile(strictMinBedrooms: value),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Chambres max strict'),
                    value: buyerProfile?.strictMaxBedrooms ?? false,
                    onChanged: (value) => onBuyerProfileChanged(
                      _copyBuyerProfile(strictMaxBedrooms: value),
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
                    initialValue: buyerProfile?.minLivingArea?.toString() ?? '',
                    decoration: const InputDecoration(
                      labelText: 'Surface min',
                      suffixText: 'm²',
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (val) => onBuyerProfileChanged(
                      _copyBuyerProfile(minLivingArea: _parseNumber(val)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    initialValue: buyerProfile?.maxLivingArea?.toString() ?? '',
                    decoration: const InputDecoration(
                      labelText: 'Surface max',
                      suffixText: 'm²',
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (val) => onBuyerProfileChanged(
                      _copyBuyerProfile(maxLivingArea: _parseNumber(val)),
                    ),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Surface min stricte'),
                    value: buyerProfile?.strictMinLivingArea ?? false,
                    onChanged: (value) => onBuyerProfileChanged(
                      _copyBuyerProfile(strictMinLivingArea: value),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Surface max stricte'),
                    value: buyerProfile?.strictMaxLivingArea ?? false,
                    onChanged: (value) => onBuyerProfileChanged(
                      _copyBuyerProfile(strictMaxLivingArea: value),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Parking requis'),
              value: buyerProfile?.parkingRequired ?? false,
              onChanged: (value) => onBuyerProfileChanged(
                _copyBuyerProfile(parkingRequired: value),
              ),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Parking strict'),
              value: buyerProfile?.strictParkingRequired ?? false,
              onChanged: (value) => onBuyerProfileChanged(
                _copyBuyerProfile(strictParkingRequired: value),
              ),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Terrasse requise'),
              value: buyerProfile?.terraceRequired ?? false,
              onChanged: (value) => onBuyerProfileChanged(
                _copyBuyerProfile(terraceRequired: value),
              ),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Terrasse stricte'),
              value: buyerProfile?.strictTerraceRequired ?? false,
              onChanged: (value) => onBuyerProfileChanged(
                _copyBuyerProfile(strictTerraceRequired: value),
              ),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Jardin requis'),
              value: buyerProfile?.gardenRequired ?? false,
              onChanged: (value) => onBuyerProfileChanged(
                _copyBuyerProfile(gardenRequired: value),
              ),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Jardin strict'),
              value: buyerProfile?.strictGardenRequired ?? false,
              onChanged: (value) => onBuyerProfileChanged(
                _copyBuyerProfile(strictGardenRequired: value),
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (isTenant) ...[
            const SizedBox(height: 16),
            Text(
              'Profil Locataire',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: _formatNumber(tenantProfile?.monthlyCapacity),
              decoration: const InputDecoration(
                labelText: 'Capacité mensuelle',
                suffixText: '€/mois',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                ThousandsSeparatorInputFormatter(),
              ],
              onChanged: (val) => onTenantProfileChanged(
                TenantProfile(
                  monthlyCapacity: _parseNumber(val),
                  preferredDuration: tenantProfile?.preferredDuration,
                  leaseType: tenantProfile?.leaseType,
                  numberOfLeasesSigned:
                      tenantProfile?.numberOfLeasesSigned ?? 0,
                  incidents: tenantProfile?.incidents ?? 0,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: tenantProfile?.preferredDuration ?? '',
              decoration: const InputDecoration(labelText: 'Durée préférée'),
              onChanged: (val) => onTenantProfileChanged(
                TenantProfile(
                  monthlyCapacity: tenantProfile?.monthlyCapacity,
                  preferredDuration: val,
                  leaseType: tenantProfile?.leaseType,
                  numberOfLeasesSigned:
                      tenantProfile?.numberOfLeasesSigned ?? 0,
                  incidents: tenantProfile?.incidents ?? 0,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (isOwner) ...[
            const SizedBox(height: 16),
            Text(
              'Profil Propriétaire',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: ownerProfile?.strategy ?? '',
              decoration: const InputDecoration(labelText: 'Stratégie'),
              onChanged: (val) => onOwnerProfileChanged(
                OwnerProfile(
                  portfolioPropertyIds:
                      ownerProfile?.portfolioPropertyIds ?? [],
                  strategy: val,
                  serenityIndex: ownerProfile?.serenityIndex,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (!isBuyer && !isTenant && !isOwner)
            const Text('Aucun rôle sélectionné pour le profil.'),
        ],
      ),
    );
  }
}

// Placeholder for StepLiaisons
class StepLiaisons extends StatelessWidget {
  final List<String> linkedPropertyIds;
  final ValueChanged<List<String>> onLinkedPropertyIdsChanged;
  final List<String> linkedDealIds;
  final ValueChanged<List<String>> onLinkedDealIdsChanged;
  final String? contactId;
  final String? contactLabel;
  final String? contactAgencyId;
  final VoidCallback? onDealCreated;

  const StepLiaisons({
    required this.linkedPropertyIds,
    required this.onLinkedPropertyIdsChanged,
    required this.linkedDealIds,
    required this.onLinkedDealIdsChanged,
    this.contactId,
    this.contactLabel,
    this.contactAgencyId,
    this.onDealCreated,
    super.key,
  });

  bool get _canCreateDeal {
    return (contactId ?? '').trim().isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PropertyLinkSection(
            selectedPropertyIds: linkedPropertyIds,
            onSelectedPropertyIdsChanged: onLinkedPropertyIdsChanged,
          ),
          const SizedBox(height: 24),
          Text('Deals liés', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            '${linkedDealIds.length} deal(s) lié(s)',
            style: const TextStyle(color: Colors.grey),
          ),
          if (!_canCreateDeal)
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'Enregistrez d\'abord le contact pour créer un deal lié.',
                style: TextStyle(color: Colors.orange),
              ),
            ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: _canCreateDeal ? () => _openCreateDeal(context) : null,
            icon: const Icon(Icons.add),
            label: const Text('Créer un deal'),
          ),
        ],
      ),
    );
  }

  Future<void> _openCreateDeal(BuildContext context) async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => TransactionCreateDrawer(
          initialContactId: contactId,
          initialContactLabel: contactLabel,
          initialContactAgencyId: contactAgencyId,
        ),
      ),
    );

    if (created == true) {
      onDealCreated?.call();
    }
  }
}

// Placeholder for StepFirstAction
class StepFirstAction extends ConsumerStatefulWidget {
  final String? firstActionNote;
  final ValueChanged<String?> onFirstActionNoteChanged;
  final List<ContactInteraction> interactions;
  final ValueChanged<List<ContactInteraction>> onInteractionsChanged;
  final String? contactId;

  const StepFirstAction({
    required this.firstActionNote,
    required this.onFirstActionNoteChanged,
    this.interactions = const [],
    required this.onInteractionsChanged,
    this.contactId,
    super.key,
  });

  @override
  ConsumerState<StepFirstAction> createState() => _StepFirstActionState();
}

class _StepFirstActionState extends ConsumerState<StepFirstAction> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Timeline & Tâches',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _showAddInteractionDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('Ajouter une interaction'),
          ),
          const SizedBox(height: 16),
          if (widget.interactions.isEmpty)
            const Text(
              'Aucune interaction',
              style: TextStyle(color: Colors.grey),
            )
          else
            ...widget.interactions.map(
              (i) => _buildInteractionTile(context, i),
            ),
          const SizedBox(height: 24),
          Text('Note', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: widget.firstActionNote,
            decoration: const InputDecoration(
              labelText: 'Note de première action',
              hintText: 'Ajouter une note...',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
            onChanged: widget.onFirstActionNoteChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildInteractionTile(
    BuildContext context,
    ContactInteraction interaction,
  ) {
    final index = widget.interactions.indexOf(interaction);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(_getInteractionIcon(interaction.type)),
        ),
        title: Text(interaction.type),
        subtitle: Text(_formatDate(interaction.date)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: () =>
                  _showEditInteractionDialog(context, interaction, index),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Supprimer l\'interaction'),
                    content: const Text(
                      'Êtes-vous sûr de vouloir supprimer cette interaction ?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Annuler'),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        child: const Text('Supprimer'),
                      ),
                    ],
                  ),
                );

                if (confirmed != true) return;

                if (widget.contactId != null && widget.contactId!.isNotEmpty) {
                  try {
                    final useCase = ref.read(deleteInteractionUseCaseProvider);
                    await useCase(widget.contactId!, index);

                    // Invalider le cache du contact pour forcer le rechargement
                    ref.invalidate(contactDetailProvider(widget.contactId!));
                    ref.invalidate(contactsProvider);

                    // Recharger le contact
                    final getContactUseCase = ref.read(
                      getContactByIdUseCaseProvider,
                    );
                    final updatedContact = await getContactUseCase(
                      widget.contactId!,
                    );
                    widget.onInteractionsChanged(updatedContact.interactions);

                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Interaction supprimée'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  } catch (e) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Erreur: ${e.toString()}'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                } else {
                  final updated = List<ContactInteraction>.from(
                    widget.interactions,
                  )..remove(interaction);
                  widget.onInteractionsChanged(updated);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  IconData _getInteractionIcon(String type) {
    switch (type.toLowerCase()) {
      case 'appel':
        return Icons.phone;
      case 'rdv':
      case 'rendez-vous':
        return Icons.event;
      case 'visite':
        return Icons.home;
      case 'email':
        return Icons.email;
      case 'offre':
        return Icons.description;
      default:
        return Icons.chat;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} à ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  void _showAddInteractionDialog(BuildContext context) async {
    String type = 'Appel';
    DateTime date = DateTime.now();
    String? notes;

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ajouter une interaction'),
        content: StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: type,
                items: ['Appel', 'RDV', 'Visite', 'Email', 'Offre', 'Autre']
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) => setState(() => type = v!),
                decoration: const InputDecoration(labelText: 'Type'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Notes'),
                maxLines: 2,
                onChanged: (v) => notes = v,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      final newInteraction = ContactInteraction(
        type: type,
        date: date,
        notes: notes,
        createdBy: '',
      );

      // Si on est en mode édition (contactId existe), appeler l'API
      if (widget.contactId != null && widget.contactId!.isNotEmpty) {
        try {
          final useCase = ref.read(addInteractionUseCaseProvider);
          await useCase(widget.contactId!, newInteraction);

          // Recharger le contact pour avoir les interactions à jour
          final getContactUseCase = ref.read(getContactByIdUseCaseProvider);
          final updatedContact = await getContactUseCase(widget.contactId!);

          // Mettre à jour l'état local avec les interactions du serveur
          final updated = updatedContact.interactions;
          widget.onInteractionsChanged(updated);

          // Rafraîchir la liste
          ref.invalidate(contactsProvider);

          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Interaction ajoutée avec succès'),
              backgroundColor: Colors.green,
            ),
          );
        } catch (e) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        // Mode création - juste mettre à jour l'état local
        final updated = List<ContactInteraction>.from(widget.interactions)
          ..add(newInteraction);
        widget.onInteractionsChanged(updated);
      }
    }
  }

  void _showEditInteractionDialog(
    BuildContext context,
    ContactInteraction interaction,
    int index,
  ) async {
    String type = interaction.type;
    String? notes = interaction.notes;

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Modifier l\'interaction'),
        content: StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: type,
                items: ['Appel', 'RDV', 'Visite', 'Email', 'Offre', 'Autre']
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) => setState(() => type = v!),
                decoration: const InputDecoration(labelText: 'Type'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: notes,
                decoration: const InputDecoration(labelText: 'Notes'),
                maxLines: 2,
                onChanged: (v) => notes = v,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Modifier'),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      if (widget.contactId != null && widget.contactId!.isNotEmpty) {
        try {
          final deleteUseCase = ref.read(deleteInteractionUseCaseProvider);
          await deleteUseCase(widget.contactId!, index);

          final newInteraction = ContactInteraction(
            type: type,
            date: interaction.date,
            notes: notes,
            createdBy: interaction.createdBy,
            propertyId: interaction.propertyId,
            dealId: interaction.dealId,
          );

          final addUseCase = ref.read(addInteractionUseCaseProvider);
          await addUseCase(widget.contactId!, newInteraction);

          ref.invalidate(contactDetailProvider(widget.contactId!));
          ref.invalidate(contactsProvider);

          final getContactUseCase = ref.read(getContactByIdUseCaseProvider);
          final updatedContact = await getContactUseCase(widget.contactId!);
          widget.onInteractionsChanged(updatedContact.interactions);

          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Interaction modifiée'),
              backgroundColor: Colors.green,
            ),
          );
        } catch (e) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        final updated = List<ContactInteraction>.from(widget.interactions);
        updated[index] = ContactInteraction(
          type: type,
          date: interaction.date,
          notes: notes,
          createdBy: interaction.createdBy,
          propertyId: interaction.propertyId,
          dealId: interaction.dealId,
        );
        widget.onInteractionsChanged(updated);
      }
    }
  }
}
