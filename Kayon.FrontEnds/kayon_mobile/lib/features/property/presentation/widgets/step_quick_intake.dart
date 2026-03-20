import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/property.dart';
import '../../../../shared/widgets/thousands_separator_formatter.dart';
import 'mobile_horizontal_choice_field.dart';

class StepQuickIntake extends StatelessWidget {
  const StepQuickIntake({
    super.key,
    required this.titleController,
    required this.priceController,
    required this.cityController,
    required this.postalCodeController,
    required this.livingAreaController,
    required this.roomsCountController,
    required this.isEditing,
    required this.selectedPropertyType,
    required this.onPropertyTypeChanged,
    required this.selectedTransactionType,
    required this.onTransactionTypeChanged,
    required this.selectedStatus,
    required this.onStatusChanged,
  });

  final TextEditingController titleController;
  final TextEditingController priceController;
  final TextEditingController cityController;
  final TextEditingController postalCodeController;
  final TextEditingController livingAreaController;
  final TextEditingController roomsCountController;
  final bool isEditing;

  final PropertyType selectedPropertyType;
  final ValueChanged<PropertyType> onPropertyTypeChanged;
  final TransactionType selectedTransactionType;
  final ValueChanged<TransactionType> onTransactionTypeChanged;
  final PropertyStatus selectedStatus;
  final ValueChanged<PropertyStatus> onStatusChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Renseignez les informations essentielles. Vous pourrez completer les details ensuite.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: 16),
          Text('Type de bien', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          DropdownButtonFormField<PropertyType>(
            initialValue: selectedPropertyType,
            items: PropertyType.values
                .map(
                  (type) => DropdownMenuItem(
                    value: type,
                    child: Text(_propertyTypeLabel(type)),
                  ),
                )
                .toList(),
            onChanged: isEditing
                ? null
                : (value) {
                    if (value != null) {
                      onPropertyTypeChanged(value);
                    }
                  },
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
          if (isEditing) ...[
            const SizedBox(height: 6),
            Text(
              'Type de bien non modifiable en edition.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 12),
          Text('Transaction', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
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
              hintText: 'Ex: T3 lumineux avec balcon',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Titre obligatoire';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: priceController,
            decoration: InputDecoration(
              labelText: _priceLabel(selectedTransactionType),
              border: const OutlineInputBorder(),
              suffixText: selectedTransactionType == TransactionType.rental
                  ? 'EUR/mois'
                  : 'EUR',
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              ThousandsSeparatorInputFormatter(),
            ],
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Prix obligatoire';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: postalCodeController,
                  decoration: const InputDecoration(
                    labelText: 'Code postal *',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Code postal obligatoire';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: TextFormField(
                  controller: cityController,
                  decoration: const InputDecoration(
                    labelText: 'Ville *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Ville obligatoire';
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
                child: TextFormField(
                  controller: livingAreaController,
                  decoration: const InputDecoration(
                    labelText: 'Surface habitable',
                    border: OutlineInputBorder(),
                    suffixText: 'm²',
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: roomsCountController,
                  decoration: const InputDecoration(
                    labelText: 'Pieces',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
        ],
      ),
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
                icon: Icon(option.icon),
                label: Text(option.label),
              ),
            )
            .toList(growable: false),
        selected: {selectedTransactionType},
        onSelectionChanged: isEditing
            ? null
            : (selection) {
                onTransactionTypeChanged(selection.first);
              },
      );
    }

    return IgnorePointer(
      ignoring: isEditing,
      child: Opacity(
        opacity: isEditing ? 0.6 : 1,
        child: MobileHorizontalChoiceField<TransactionType>(
          options: options,
          value: selectedTransactionType,
          onChanged: onTransactionTypeChanged,
        ),
      ),
    );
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
      case PropertyType.office:
        return 'Bureau';
      case PropertyType.building:
        return 'Immeuble';
      case PropertyType.parking:
        return 'Parking';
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

  String _priceLabel(TransactionType transactionType) {
    if (transactionType == TransactionType.rental) {
      return 'Loyer mensuel *';
    }
    return 'Prix *';
  }
}
