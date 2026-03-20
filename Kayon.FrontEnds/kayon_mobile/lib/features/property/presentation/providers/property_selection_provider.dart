import 'package:flutter_riverpod/flutter_riverpod.dart';

class PropertySelectionNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};

  void toggleSelection(String propertyId) {
    if (state.contains(propertyId)) {
      state = {...state}..remove(propertyId);
    } else {
      state = {...state, propertyId};
    }
  }

  void selectAll(List<String> propertyIds) {
    state = {...propertyIds};
  }

  void clearSelection() {
    state = {};
  }

  bool isSelected(String propertyId) {
    return state.contains(propertyId);
  }
}

final propertySelectionProvider =
    NotifierProvider<PropertySelectionNotifier, Set<String>>(
  PropertySelectionNotifier.new,
);
