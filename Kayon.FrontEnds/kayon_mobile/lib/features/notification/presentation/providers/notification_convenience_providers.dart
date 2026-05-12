import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'notification_riverpod_notifier.dart';

/// Convenience provider for accessing notification UI state
final notificationCountProvider = Provider<int>((ref) {
  final state = ref.watch(notificationNotifierProvider);
  return state.unreadCount;
});

/// Convenience provider for accessing notifications list
final notificationListProvider = Provider<List>((ref) {
  final state = ref.watch(notificationNotifierProvider);
  return state.notifications;
});

/// Convenience provider for notification loading state
final notificationIsLoadingProvider = Provider<bool>((ref) {
  final state = ref.watch(notificationNotifierProvider);
  return state.isLoading;
});

/// Convenience provider for notification error state
final notificationErrorProvider = Provider<String?>((ref) {
  final state = ref.watch(notificationNotifierProvider);
  return state.error;
});

/// Convenience provider for checking if more notifications can be loaded
final notificationHasMoreProvider = Provider<bool>((ref) {
  final state = ref.watch(notificationNotifierProvider);
  return state.hasMore;
});
