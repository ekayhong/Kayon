import 'package:flutter_riverpod/flutter_riverpod.dart';

class PropertyFilters {
  final Set<String> propertyTypes;
  final double? minSurface;
  final double? maxSurface;
  final int? minRooms;
  final Set<String> equipments;

  PropertyFilters({
    this.propertyTypes = const {},
    this.minSurface,
    this.maxSurface,
    this.minRooms,
    this.equipments = const {},
  });

  PropertyFilters copyWith({
    Set<String>? propertyTypes,
    double? minSurface,
    double? maxSurface,
    int? minRooms,
    Set<String>? equipments,
  }) {
    return PropertyFilters(
      propertyTypes: propertyTypes ?? this.propertyTypes,
      minSurface: minSurface ?? this.minSurface,
      maxSurface: maxSurface ?? this.maxSurface,
      minRooms: minRooms ?? this.minRooms,
      equipments: equipments ?? this.equipments,
    );
  }

  bool get hasActiveFilters =>
      propertyTypes.isNotEmpty ||
      minSurface != null ||
      maxSurface != null ||
      minRooms != null ||
      equipments.isNotEmpty;

  List<String> get activeFilterLabels {
    final labels = <String>[];
    if (minSurface != null) labels.add('Min ${minSurface!.toInt()}m²');
    if (maxSurface != null) labels.add('Max ${maxSurface!.toInt()}m²');
    if (minRooms != null) labels.add('$minRooms+ pièces');
    for (final eq in equipments) {
      labels.add(eq);
    }
    return labels;
  }
}

class PropertyFiltersNotifier extends Notifier<PropertyFilters> {
  @override
  PropertyFilters build() => PropertyFilters();

  void togglePropertyType(String type) {
    final types = Set<String>.from(state.propertyTypes);
    if (types.contains(type)) {
      types.remove(type);
    } else {
      types.add(type);
    }
    state = state.copyWith(propertyTypes: types);
  }

  void setMinSurface(double? value) {
    state = state.copyWith(minSurface: value);
  }

  void setMaxSurface(double? value) {
    state = state.copyWith(maxSurface: value);
  }

  void setMinRooms(int? value) {
    state = state.copyWith(minRooms: value);
  }

  void toggleEquipment(String equipment) {
    final equipments = Set<String>.from(state.equipments);
    if (equipments.contains(equipment)) {
      equipments.remove(equipment);
    } else {
      equipments.add(equipment);
    }
    state = state.copyWith(equipments: equipments);
  }

  void removeFilter(String label) {
    if (label.startsWith('Min ')) {
      setMinSurface(null);
    } else if (label.startsWith('Max ')) {
      setMaxSurface(null);
    } else if (label.contains('pièces')) {
      setMinRooms(null);
    } else if (state.equipments.contains(label)) {
      toggleEquipment(label);
    }
  }

  void clearAll() {
    state = PropertyFilters();
  }
}

final propertyFiltersProvider = NotifierProvider<PropertyFiltersNotifier, PropertyFilters>(
  PropertyFiltersNotifier.new,
);
