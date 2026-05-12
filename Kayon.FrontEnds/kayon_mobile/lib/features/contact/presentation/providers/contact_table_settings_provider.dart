import 'package:flutter_riverpod/flutter_riverpod.dart';

// Modèle pour une colonne de table
class ContactTableColumn {
  final String id;
  final String label;
  final bool visible;
  final bool sortable;
  final double? fixedWidth;
  final int order;

  ContactTableColumn({
    required this.id,
    required this.label,
    required this.visible,
    required this.sortable,
    this.fixedWidth,
    required this.order,
  });

  ContactTableColumn copyWith({
    String? id,
    String? label,
    bool? visible,
    bool? sortable,
    double? fixedWidth,
    int? order,
  }) {
    return ContactTableColumn(
      id: id ?? this.id,
      label: label ?? this.label,
      visible: visible ?? this.visible,
      sortable: sortable ?? this.sortable,
      fixedWidth: fixedWidth ?? this.fixedWidth,
      order: order ?? this.order,
    );
  }
}

// Colonnes par défaut
final _defaultColumns = [
  ContactTableColumn(
    id: 'name',
    label: 'Nom',
    visible: true,
    sortable: true,
    order: 0,
  ),
  ContactTableColumn(
    id: 'email',
    label: 'Email',
    visible: true,
    sortable: true,
    fixedWidth: 200,
    order: 1,
  ),
  ContactTableColumn(
    id: 'phone',
    label: 'Téléphone',
    visible: true,
    sortable: false,
    fixedWidth: 150,
    order: 2,
  ),
  ContactTableColumn(
    id: 'roles',
    label: 'Rôles',
    visible: true,
    sortable: false,
    fixedWidth: 200,
    order: 3,
  ),
  ContactTableColumn(
    id: 'status',
    label: 'Statut',
    visible: true,
    sortable: true,
    fixedWidth: 150,
    order: 4,
  ),
  ContactTableColumn(
    id: 'actions',
    label: 'Actions',
    visible: true,
    sortable: false,
    fixedWidth: 100,
    order: 5,
  ),
];

// Provider pour les colonnes
class ContactTableColumnsNotifier extends Notifier<List<ContactTableColumn>> {
  @override
  List<ContactTableColumn> build() => List.from(_defaultColumns);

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
    final columns = List<ContactTableColumn>.from(state);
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

final contactTableColumnsProvider =
    NotifierProvider<ContactTableColumnsNotifier, List<ContactTableColumn>>(
  ContactTableColumnsNotifier.new,
);
