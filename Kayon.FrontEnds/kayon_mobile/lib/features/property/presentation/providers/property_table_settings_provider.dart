import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'property_providers.dart';

// Modèle pour une colonne de table
class PropertyTableColumn {
  final String id;
  final String label;
  final bool visible;
  final bool sortable;
  final double? fixedWidth;
  final int order;

  PropertyTableColumn({
    required this.id,
    required this.label,
    required this.visible,
    required this.sortable,
    this.fixedWidth,
    required this.order,
  });

  PropertyTableColumn copyWith({
    String? id,
    String? label,
    bool? visible,
    bool? sortable,
    double? fixedWidth,
    int? order,
  }) {
    return PropertyTableColumn(
      id: id ?? this.id,
      label: label ?? this.label,
      visible: visible ?? this.visible,
      sortable: sortable ?? this.sortable,
      fixedWidth: fixedWidth ?? this.fixedWidth,
      order: order ?? this.order,
    );
  }
}

// Modèle pour les filtres
class PropertyTableFilters {
  final double? minPrice;
  final double? maxPrice;
  final String? propertyType;
  final String? transactionType;
  final String? status;
  final String? city;
  final int? minRooms;
  final int? minBedrooms;
  final double? minArea;

  PropertyTableFilters({
    this.minPrice,
    this.maxPrice,
    this.propertyType,
    this.transactionType,
    this.status,
    this.city,
    this.minRooms,
    this.minBedrooms,
    this.minArea,
  });

  bool get hasActiveFilters =>
      minPrice != null ||
      maxPrice != null ||
      propertyType != null ||
      transactionType != null ||
      status != null ||
      city != null ||
      minRooms != null ||
      minBedrooms != null ||
      minArea != null;

  int get activeFiltersCount {
    int count = 0;
    if (minPrice != null || maxPrice != null) count++;
    if (propertyType != null) count++;
    if (transactionType != null) count++;
    if (status != null) count++;
    if (city != null) count++;
    if (minRooms != null) count++;
    if (minBedrooms != null) count++;
    if (minArea != null) count++;
    return count;
  }

  Map<String, dynamic> toQueryParams() {
    final params = <String, dynamic>{};
    if (minPrice != null) params['minPrice'] = minPrice;
    if (maxPrice != null) params['maxPrice'] = maxPrice;
    if (propertyType != null) params['propertyType'] = propertyType;
    if (transactionType != null) params['transactionType'] = transactionType;
    if (status != null) params['status'] = status;
    if (city != null) params['city'] = city;
    if (minRooms != null) params['minRooms'] = minRooms;
    if (minBedrooms != null) params['minBedrooms'] = minBedrooms;
    if (minArea != null) params['minArea'] = minArea;
    return params;
  }
}

// Colonnes par défaut
final _defaultColumns = [
  PropertyTableColumn(
    id: 'title',
    label: 'Titre',
    visible: true,
    sortable: true,
    order: 0,
  ),
  PropertyTableColumn(
    id: 'propertyType',
    label: 'Type de bien',
    visible: true,
    sortable: true,
    fixedWidth: 140,
    order: 1,
  ),
  PropertyTableColumn(
    id: 'price',
    label: 'Prix',
    visible: true,
    sortable: true,
    fixedWidth: 130,
    order: 2,
  ),
  PropertyTableColumn(
    id: 'location',
    label: 'Localisation',
    visible: true,
    sortable: true,
    order: 3,
  ),
  PropertyTableColumn(
    id: 'transactionType',
    label: 'Transaction',
    visible: true,
    sortable: true,
    fixedWidth: 110,
    order: 4,
  ),
  PropertyTableColumn(
    id: 'status',
    label: 'Statut',
    visible: true,
    sortable: true,
    fixedWidth: 120,
    order: 5,
  ),
  PropertyTableColumn(
    id: 'area',
    label: 'Surface hab.',
    visible: true,
    sortable: true,
    fixedWidth: 100,
    order: 6,
  ),
  PropertyTableColumn(
    id: 'landArea',
    label: 'Surface terrain',
    visible: false,
    sortable: true,
    fixedWidth: 120,
    order: 7,
  ),
  PropertyTableColumn(
    id: 'rooms',
    label: 'Pièces',
    visible: true,
    sortable: true,
    fixedWidth: 70,
    order: 8,
  ),
  PropertyTableColumn(
    id: 'bedrooms',
    label: 'Chambres',
    visible: true,
    sortable: true,
    fixedWidth: 80,
    order: 9,
  ),
  PropertyTableColumn(
    id: 'createdAt',
    label: 'Date création',
    visible: false,
    sortable: true,
    fixedWidth: 120,
    order: 10,
  ),
  PropertyTableColumn(
    id: 'updatedAt',
    label: 'Dernière MAJ',
    visible: false,
    sortable: true,
    fixedWidth: 120,
    order: 11,
  ),
  PropertyTableColumn(
    id: 'actions',
    label: 'Actions',
    visible: true,
    sortable: false,
    fixedWidth: 100,
    order: 12,
  ),
];

// Provider pour les colonnes (simple StateProvider)
class PropertyTableColumnsNotifier extends Notifier<List<PropertyTableColumn>> {
  @override
  List<PropertyTableColumn> build() => List.from(_defaultColumns);

  void toggleColumnVisibility(String columnId, bool visible) {
    state = state.map((col) {
      if (col.id == columnId) {
        return col.copyWith(visible: visible);
      }
      return col;
    }).toList();
  }

  void reorderColumns(int oldIndex, int newIndex) {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    final columns = List<PropertyTableColumn>.from(state);
    final column = columns.removeAt(oldIndex);
    columns.insert(newIndex, column);

    // Mettre à jour les ordres
    state = columns.asMap().entries.map((entry) {
      return entry.value.copyWith(order: entry.key);
    }).toList();
  }

  void updateColumnWidth(String columnId, double width) {
    state = state.map((col) {
      if (col.id == columnId) {
        return col.copyWith(fixedWidth: width);
      }
      return col;
    }).toList();
  }

  void resetToDefault() {
    state = List.from(_defaultColumns);
  }
}

final propertyTableColumnsProvider =
    NotifierProvider<PropertyTableColumnsNotifier, List<PropertyTableColumn>>(
      PropertyTableColumnsNotifier.new,
    );

// Provider pour les filtres
class PropertyTableFiltersNotifier extends Notifier<PropertyTableFilters> {
  @override
  PropertyTableFilters build() => PropertyTableFilters();

  void updateFilters(PropertyTableFilters filters) {
    state = filters;
    // Invalider allPropertiesProvider pour forcer le rechargement
    ref.invalidate(allPropertiesProvider);
  }

  void clearFilters() {
    state = PropertyTableFilters();
    ref.invalidate(allPropertiesProvider);
  }
}

final propertyTableFiltersProvider =
    NotifierProvider<PropertyTableFiltersNotifier, PropertyTableFilters>(
      PropertyTableFiltersNotifier.new,
    );
