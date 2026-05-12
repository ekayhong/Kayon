import 'package:flutter_riverpod/flutter_riverpod.dart';

class ContactSelectionNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};

  void toggleSelection(String contactId) {
    final newSet = Set<String>.from(state);
    if (newSet.contains(contactId)) {
      newSet.remove(contactId);
    } else {
      newSet.add(contactId);
    }
    state = newSet;
  }

  void clearSelection() {
    state = {};
  }

  void selectAll(List<String> contactIds) {
    state = Set<String>.from(contactIds);
  }
}

final contactSelectionProvider = NotifierProvider<ContactSelectionNotifier, Set<String>>(
  ContactSelectionNotifier.new,
);
