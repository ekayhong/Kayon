import 'package:freezed_annotation/freezed_annotation.dart';
import '../../data/models/app_notification_model.dart';

part 'notification_state.freezed.dart';

enum NotificationNetworkStatus { idle, loading, unavailable, restored }

/// Immutable notification state for Riverpod
@freezed
abstract class NotificationState with _$NotificationState {
  const factory NotificationState({
    required List<AppNotification> notifications,
    required int unreadCount,
    required bool isLoading,
    required String? error,
    required bool hasMore,
    required int currentPage,
    required NotificationNetworkStatus networkStatus,
  }) = _NotificationState;

  const NotificationState._();

  /// Empty/initial state
  factory NotificationState.empty() => const NotificationState(
    notifications: [],
    unreadCount: 0,
    isLoading: false,
    error: null,
    hasMore: true,
    currentPage: 1,
    networkStatus: NotificationNetworkStatus.idle,
  );
}
