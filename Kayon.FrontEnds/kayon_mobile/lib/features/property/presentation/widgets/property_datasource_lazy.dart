import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import '../../domain/entities/property_list_item.dart';
import '../../../../shared/widgets/actions_column_widget.dart';
import '../../../../shared/widgets/agency_identity_badge.dart';

/// Datasource optimisé pour le chargement infini avec scrolling virtuel
/// Utilise le lazy loading pour éviter de créer tous les DataGridRow d'un coup
class PropertyLazyLoadingDataSource extends DataGridSource {
  PropertyLazyLoadingDataSource({
    required List<PropertyListItem> initialProperties,
    required this.onPropertyTap,
    required Set<String> selectedPropertyIds,
    required this.onSelectionChanged,
    required this.colorScheme,
    required this.visibleColumns,
    required this.columnOrder,
    required this.getCellValue,
    required Map<String, String> agencyNamesById,
    required Map<String, String> agencyBrandColorsById,
    this.onLoadMore,
    this.onProspectsTap,
    this.onSocial,
    this.onEdit,
    this.onArchive,
  }) : _selectedPropertyIds = selectedPropertyIds,
       _agencyNamesById = agencyNamesById,
       _agencyBrandColorsById = agencyBrandColorsById {
    properties = List.from(initialProperties);
  }

  List<PropertyListItem> properties = [];
  final Function(PropertyListItem)? onPropertyTap;
  Set<String> _selectedPropertyIds;
  final Function(Set<String>)? onSelectionChanged;
  final ColorScheme colorScheme;
  final Map<String, bool> visibleColumns;
  final List<String> columnOrder;
  final dynamic Function(PropertyListItem, String) getCellValue;
  Map<String, String> _agencyNamesById;
  Map<String, String> _agencyBrandColorsById;
  final Future<List<PropertyListItem>> Function(int pageIndex)? onLoadMore;
  final Function(PropertyListItem)? onProspectsTap;
  final Function(PropertyListItem)? onSocial;
  final Function(PropertyListItem)? onEdit;
  final Function(PropertyListItem)? onArchive;

  // Cache pour les DataGridRow déjà créés
  final Map<int, DataGridRow> _rowCache = {};

  // Méthode pour mettre à jour la sélection
  void updateSelection(Set<String> newSelection) {
    _selectedPropertyIds = newSelection;
    notifyListeners(); // Force le rebuild des checkboxes
  }

  @override
  List<DataGridRow> get rows {
    // Retourner une liste de la bonne taille sans créer tous les objets
    return List.generate(properties.length, (index) => _getRow(index));
  }

  // Création lazy des DataGridRow - seulement quand nécessaire
  DataGridRow _getRow(int index) {
    // Vérifier le cache d'abord
    if (_rowCache.containsKey(index)) {
      return _rowCache[index]!;
    }

    // Créer le row seulement si pas en cache
    final property = properties[index];

    final cells = <DataGridCell>[
      DataGridCell<String>(columnName: 'selected', value: property.id),
    ];

    // Ajouter les cellules dans le meme ordre que les colonnes du grid.
    for (final columnName in columnOrder) {
      if (columnName == 'actions') {
        // Pour la colonne actions, passer la propriété complète
        cells.add(
          DataGridCell<PropertyListItem>(
            columnName: 'actions',
            value: property,
          ),
        );
      } else {
        final value = getCellValue(property, columnName);
        cells.add(DataGridCell(columnName: columnName, value: value));
      }
    }

    final row = DataGridRow(cells: cells);

    // Mettre en cache (limiter la taille du cache)
    if (_rowCache.length < 100) {
      _rowCache[index] = row;
    }

    return row;
  }

  @override
  DataGridRowAdapter buildRow(DataGridRow row) {
    return DataGridRowAdapter(
      cells: row.getCells().map<Widget>((dataGridCell) {
        final columnName = dataGridCell.columnName;
        final value = dataGridCell.value;

        switch (columnName) {
          case 'selected':
            final propertyId = value as String;
            final isSelected = _selectedPropertyIds.contains(propertyId);

            return Container(
              padding: const EdgeInsets.all(8),
              alignment: Alignment.center,
              child: Checkbox(
                value: isSelected,
                onChanged: (newValue) {
                  final newSelection = Set<String>.from(_selectedPropertyIds);
                  if (newValue == true) {
                    newSelection.add(propertyId);
                  } else {
                    newSelection.remove(propertyId);
                  }
                  onSelectionChanged?.call(newSelection);
                },
              ),
            );

          case 'reference':
            final property = value as PropertyListItem;
            final agencyColor = _resolveAgencyColor(property.agencyId);
            return RepaintBoundary(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                alignment: Alignment.centerLeft,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 4,
                      height: 34,
                      decoration: BoxDecoration(
                        color: agencyColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            property.displayReference,
                            style: TextStyle(
                              fontSize: 12,
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w400,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            property.title,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );

          case 'status':
            final statusData = value as Map<String, dynamic>;
            final status = statusData['text'] as String;
            final statusColor = statusData['color'] as Color;

            return RepaintBoundary(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: statusColor,
                    ),
                  ),
                ),
              ),
            );

          case 'price':
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.centerRight,
              child: Text(
                value as String,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.primary,
                ),
              ),
            );

          case 'potentialProspectsCount':
            return const SizedBox.shrink();

          // Colonnes texte alignées à gauche
          case 'type':
          case 'city':
          case 'postalCode':
          case 'transactionType':
          case 'createdAt':
          case 'updatedAt':
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.centerLeft,
              child: Text(
                value as String,
                style: const TextStyle(fontSize: 13),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            );

          // Colonnes numériques alignées à droite
          case 'bedroomsCount':
          case 'roomsCount':
          case 'livingArea':
          case 'landArea':
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.centerRight,
              child: Text(
                value as String,
                style: const TextStyle(fontSize: 13),
              ),
            );

          case 'actions':
            final property = value as PropertyListItem;
            return ActionsColumnBuilder.buildCell(
              leadingWidget: _buildProspectsMatchBadge(
                property,
                onTap: onProspectsTap != null
                    ? () => onProspectsTap!(property)
                    : null,
              ),
              onSocial: onSocial != null ? () => onSocial!(property) : null,
              onEdit: onEdit != null ? () => onEdit!(property) : null,
              onArchive: onArchive != null ? () => onArchive!(property) : null,
              isCompact: false,
            );

          case 'agency':
            final agencyId = value as String?;
            final agencyLabel = _resolveAgencyLabel(agencyId);
            final agencyColor = _resolveAgencyColor(agencyId);
            return Container(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: AgencyIdentityBadge(
                label: agencyLabel,
                color: agencyColor,
                compact: true,
                maxWidth: 160,
              ),
            );

          default:
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.centerLeft,
              child: Text(
                value?.toString() ?? '-',
                style: const TextStyle(fontSize: 13),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            );
        }
      }).toList(),
    );
  }

  void updateProperties(List<PropertyListItem> newProperties) {
    // Optimisation: vérifier si les données ont vraiment changé
    if (properties.length == newProperties.length) {
      bool hasChanges = false;
      for (int i = 0; i < properties.length; i++) {
        if (properties[i].id != newProperties[i].id) {
          hasChanges = true;
          break;
        }
      }
      if (!hasChanges) return; // Pas de changement, pas de rebuild
    }

    properties = newProperties;
    _rowCache.clear(); // Vider le cache
    notifyListeners();
  }

  void clearCache() {
    _rowCache.clear();
    notifyListeners();
  }

  void addMoreProperties(List<PropertyListItem> newProperties) {
    properties = [...properties, ...newProperties];
    _rowCache.clear(); // Vider le cache
    notifyListeners();
  }

  void updateAgencyVisuals({
    required Map<String, String> agencyNamesById,
    required Map<String, String> agencyBrandColorsById,
  }) {
    _agencyNamesById = agencyNamesById;
    _agencyBrandColorsById = agencyBrandColorsById;
    notifyListeners();
  }

  String _resolveAgencyLabel(String? agencyId) {
    if (agencyId == null || agencyId.trim().isEmpty) {
      return 'Agence inconnue';
    }

    return _agencyNamesById[agencyId] ?? agencyId;
  }

  Color _resolveAgencyColor(String? agencyId) {
    if (agencyId == null || agencyId.trim().isEmpty) {
      return colorScheme.outlineVariant;
    }

    final brandColor = _agencyBrandColorsById[agencyId];
    if (brandColor == null || brandColor.trim().isEmpty) {
      return colorScheme.primary;
    }

    try {
      final hex = brandColor.replaceAll('#', '');
      if (hex.length == 6) {
        return Color(int.parse('FF$hex', radix: 16));
      }
      if (hex.length == 8) {
        return Color(int.parse(hex, radix: 16));
      }
    } catch (_) {
      // Fallback below.
    }

    return colorScheme.primary;
  }

  Widget _buildProspectsMatchBadge(
    PropertyListItem property, {
    VoidCallback? onTap,
  }) {
    final count = property.potentialProspectsCount ?? 0;
    final displayCount = count > 99 ? '99+' : '$count';

    final badge = Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: colorScheme.tertiaryContainer.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Center(
            child: Icon(
              Icons.person_search_outlined,
              size: 17,
              color: colorScheme.onTertiaryContainer,
            ),
          ),
          Positioned(
            top: 2,
            right: 2,
            child: Container(
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                displayCount,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colorScheme.onPrimary,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    return Tooltip(
      message: 'Prospects potentiels: $count',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: badge,
        ),
      ),
    );
  }
}
