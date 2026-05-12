import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';

import '../../../../core/di/service_locator.dart';
import '../../data/models/app_notification_model.dart';
import '../../domain/repositories/notification_repository.dart';
import '../models/notification_state.dart';
import '../services/notification_realtime_service.dart';

/// Riverpod provider for NotificationRepository
final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return getIt<NotificationRepository>();
});

/// Riverpod provider for NotificationRealtimeService
final notificationRealtimeServiceProvider =
    Provider<NotificationRealtimeService>((ref) {
      return NotificationRealtimeService.instance;
    });

/// Notifier for managing notification state with Riverpod
class NotificationRiverpodNotifier extends Notifier<NotificationState> {
  late final NotificationRepository _repository;
  late final NotificationRealtimeService _realtimeService;

  StreamSubscription<AppNotification>? _realtimeSubscription;
  Timer? _restoredStatusTimer;

  @override
  NotificationState build() {
    _repository = ref.watch(notificationRepositoryProvider);
    _realtimeService = ref.watch(notificationRealtimeServiceProvider);

    // Setup lifecycle callbacks
    ref.onDispose(() {
      _cleanup();
    });

    // Bootstrap initial load
    _init();

    return NotificationState.empty();
  }

  void _init() {
    // Listen to real-time notifications
    _realtimeSubscription = _realtimeService.notificationStream.listen(
      _handleRealtimeNotification,
    );

    // Initial load (sequential to avoid parallel timeouts on slow networks)
    unawaited(_bootstrapInitialLoad());
  }

  Future<void> _bootstrapInitialLoad() async {
    await loadNotifications(refresh: true);
    await loadUnreadCount();
  }

  void _handleRealtimeNotification(AppNotification notification) {
    debugPrint(
      '[NotificationRiverpodNotifier] Real-time notification received: ${notification.title}',
    );

    // Add to the top of the list
    final updated = [notification, ...state.notifications];

    // Increment unread count if not already read
    final newUnreadCount = !notification.isRead
        ? state.unreadCount + 1
        : state.unreadCount;

    state = state.copyWith(notifications: updated, unreadCount: newUnreadCount);
  }

  /// Load notifications from the API
  Future<void> loadNotifications({bool refresh = false}) async {
    if (state.isLoading) return;

    final startPage = refresh ? 1 : state.currentPage;
    final notifications = refresh
        ? <AppNotification>[]
        : [...state.notifications];

    state = state.copyWith(
      isLoading: true,
      error: null,
      networkStatus: NotificationNetworkStatus.loading,
    );

    try {
      final page = await _repository.getNotifications(
        page: startPage,
        pageSize: 20,
        unreadOnly: false,
      );

      final allNotifications = refresh
          ? page.items
          : [...notifications, ...page.items];

      final hasMore = allNotifications.length < page.totalCount;
      final nextPage = startPage + 1;

      _markNetworkRestoredIfNeeded();

      state = state.copyWith(
        notifications: allNotifications,
        hasMore: hasMore,
        currentPage: nextPage,
        isLoading: false,
        error: null,
      );

      debugPrint(
        '[NotificationRiverpodNotifier] Loaded ${page.items.length} notifications',
      );
    } catch (e) {
      final error = _parseError(e);

      state = state.copyWith(
        isLoading: false,
        error: error,
        networkStatus: NotificationNetworkStatus.unavailable,
      );

      debugPrint(
        '[NotificationRiverpodNotifier] Error loading notifications: $e',
      );
    }
  }

  /// Load more notifications (pagination)
  Future<void> loadMore() async {
    if (!state.hasMore || state.isLoading) return;
    await loadNotifications();
  }

  /// Load unread count
  Future<void> loadUnreadCount() async {
    try {
      final count = await _repository.getUnreadCount();
      _markNetworkRestoredIfNeeded();

      state = state.copyWith(unreadCount: count);

      debugPrint('[NotificationRiverpodNotifier] Unread count: $count');
    } catch (e) {
      state = state.copyWith(
        networkStatus: NotificationNetworkStatus.unavailable,
      );

      debugPrint(
        '[NotificationRiverpodNotifier] Error loading unread count: $e',
      );
    }
  }

  void _markNetworkRestoredIfNeeded() {
    _restoredStatusTimer?.cancel();
    if (state.networkStatus == NotificationNetworkStatus.unavailable) {
      state = state.copyWith(networkStatus: NotificationNetworkStatus.restored);
      _restoredStatusTimer = Timer(const Duration(seconds: 4), () {
        state = state.copyWith(networkStatus: NotificationNetworkStatus.idle);
      });
      return;
    }

    state = state.copyWith(networkStatus: NotificationNetworkStatus.idle);
  }

  /// Mark a notification as read
  Future<void> markAsRead(String id) async {
    try {
      await _repository.markAsRead(id);

      // Update local state
      final index = state.notifications.indexWhere((n) => n.id == id);
      if (index != -1 && !state.notifications[index].isRead) {
        final updated = [...state.notifications];
        updated[index] = updated[index].copyWith(isRead: true);

        final newUnreadCount = (state.unreadCount - 1).clamp(0, 9999);

        state = state.copyWith(
          notifications: updated,
          unreadCount: newUnreadCount,
        );
      }

      debugPrint(
        '[NotificationRiverpodNotifier] Marked notification $id as read',
      );
    } catch (e) {
      debugPrint('[NotificationRiverpodNotifier] Error marking as read: $e');
    }
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    try {
      await _repository.markAllAsRead();

      // Update local state
      final updated = state.notifications
          .map((n) => n.copyWith(isRead: true))
          .toList();

      state = state.copyWith(notifications: updated, unreadCount: 0);

      debugPrint(
        '[NotificationRiverpodNotifier] Marked all notifications as read',
      );
    } catch (e) {
      debugPrint(
        '[NotificationRiverpodNotifier] Error marking all as read: $e',
      );
    }
  }

  /// Connect to real-time notifications
  Future<void> connectRealtime() async {
    try {
      await _realtimeService.connect();
      await loadUnreadCount();
      debugPrint(
        '[NotificationRiverpodNotifier] Connected to real-time service',
      );
    } catch (e) {
      debugPrint(
        '[NotificationRiverpodNotifier] Error connecting to real-time: $e',
      );
    }
  }

  /// Refresh unread count from the server
  Future<void> refreshUnreadCount() async {
    await loadUnreadCount();
  }

  /// Disconnect from real-time notifications
  Future<void> disconnectRealtime() async {
    try {
      await _realtimeService.disconnect();
      debugPrint(
        '[NotificationRiverpodNotifier] Disconnected from real-time service',
      );
    } catch (e) {
      debugPrint(
        '[NotificationRiverpodNotifier] Error disconnecting from real-time: $e',
      );
    }
  }

  String _parseError(Object e) {
    if (e is DioException &&
        (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.sendTimeout)) {
      return 'Le service de notifications ne repond pas pour le moment. Reessayez dans quelques instants.';
    }
    return e.toString();
  }

  void _cleanup() {
    _restoredStatusTimer?.cancel();
    _realtimeSubscription?.cancel();
  }
}

/// Riverpod NotifierProvider for managing notification state
final notificationNotifierProvider =
    NotifierProvider<NotificationRiverpodNotifier, NotificationState>(
      () => NotificationRiverpodNotifier(),
    );
