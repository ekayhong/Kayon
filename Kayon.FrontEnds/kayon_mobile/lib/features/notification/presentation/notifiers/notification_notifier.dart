library;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'dart:async';

import '../../data/models/app_notification_model.dart';
import '../../domain/repositories/notification_repository.dart';
import '../services/notification_realtime_service.dart';

enum NotificationNetworkStatus { idle, loading, unavailable, restored }

class NotificationNotifier extends ChangeNotifier {
  final NotificationRepository _repository;
  final NotificationRealtimeService _realtimeService;

  NotificationNotifier({
    NotificationRepository? repository,
    NotificationRealtimeService? realtimeService,
  }) : _repository = repository ?? GetIt.instance<NotificationRepository>(),
       _realtimeService =
           realtimeService ?? NotificationRealtimeService.instance {
    _init();
  }

  // State
  List<AppNotification> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  String? _error;
  int _currentPage = 1;
  bool _hasMore = true;
  NotificationNetworkStatus _networkStatus = NotificationNetworkStatus.idle;
  Timer? _restoredStatusTimer;

  StreamSubscription<AppNotification>? _realtimeSubscription;

  // Getters
  List<AppNotification> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasMore => _hasMore;
  NotificationNetworkStatus get networkStatus => _networkStatus;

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
      '[NotificationNotifier] Real-time notification received: ${notification.title}',
    );

    // Add to the top of the list
    _notifications.insert(0, notification);

    // Increment unread count if not already read
    if (!notification.isRead) {
      _unreadCount++;
    }

    notifyListeners();
  }

  /// Load notifications from the API
  Future<void> loadNotifications({bool refresh = false}) async {
    if (_isLoading) return;

    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
      _notifications.clear();
    }

    _isLoading = true;
    _error = null;
    _networkStatus = NotificationNetworkStatus.loading;
    notifyListeners();

    try {
      final page = await _repository.getNotifications(
        page: _currentPage,
        pageSize: 20,
        unreadOnly: false,
      );

      if (refresh) {
        _notifications = page.items;
      } else {
        _notifications.addAll(page.items);
      }

      _hasMore = _notifications.length < page.totalCount;
      _currentPage++;

      _markNetworkRestoredIfNeeded();

      debugPrint(
        '[NotificationNotifier] Loaded ${page.items.length} notifications',
      );
    } catch (e) {
      if (e is DioException &&
          (e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.receiveTimeout ||
              e.type == DioExceptionType.sendTimeout)) {
        _error =
            'Le service de notifications ne repond pas pour le moment. Reessayez dans quelques instants.';
        _networkStatus = NotificationNetworkStatus.unavailable;
      } else {
        _error = e.toString();
        _networkStatus = NotificationNetworkStatus.unavailable;
      }
      debugPrint('[NotificationNotifier] Error loading notifications: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load more notifications (pagination)
  Future<void> loadMore() async {
    if (!_hasMore || _isLoading) return;
    await loadNotifications();
  }

  /// Load unread count
  Future<void> loadUnreadCount() async {
    try {
      _unreadCount = await _repository.getUnreadCount();
      _markNetworkRestoredIfNeeded();
      debugPrint('[NotificationNotifier] Unread count: $_unreadCount');
      notifyListeners();
    } catch (e) {
      _networkStatus = NotificationNetworkStatus.unavailable;
      debugPrint('[NotificationNotifier] Error loading unread count: $e');
      notifyListeners();
    }
  }

  void _markNetworkRestoredIfNeeded() {
    _restoredStatusTimer?.cancel();
    if (_networkStatus == NotificationNetworkStatus.unavailable) {
      _networkStatus = NotificationNetworkStatus.restored;
      _restoredStatusTimer = Timer(const Duration(seconds: 4), () {
        _networkStatus = NotificationNetworkStatus.idle;
        notifyListeners();
      });
      return;
    }

    _networkStatus = NotificationNetworkStatus.idle;
  }

  /// Mark a notification as read
  Future<void> markAsRead(String id) async {
    try {
      await _repository.markAsRead(id);

      // Update local state
      final index = _notifications.indexWhere((n) => n.id == id);
      if (index != -1 && !_notifications[index].isRead) {
        _notifications[index] = _notifications[index].copyWith(isRead: true);
        _unreadCount = (_unreadCount - 1).clamp(0, 9999);
        notifyListeners();
      }

      debugPrint('[NotificationNotifier] Marked notification $id as read');
    } catch (e) {
      debugPrint('[NotificationNotifier] Error marking as read: $e');
    }
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    try {
      await _repository.markAllAsRead();

      // Update local state
      _notifications = _notifications
          .map((n) => n.copyWith(isRead: true))
          .toList();
      _unreadCount = 0;
      notifyListeners();

      debugPrint('[NotificationNotifier] Marked all notifications as read');
    } catch (e) {
      debugPrint('[NotificationNotifier] Error marking all as read: $e');
    }
  }

  /// Connect to real-time notifications
  Future<void> connectRealtime() async {
    try {
      await _realtimeService.connect();
      await loadUnreadCount();
      debugPrint('[NotificationNotifier] Connected to real-time service');
    } catch (e) {
      debugPrint('[NotificationNotifier] Error connecting to real-time: $e');
    }
  }

  /// Refresh unread count from the server.
  Future<void> refreshUnreadCount() async {
    await loadUnreadCount();
  }

  /// Disconnect from real-time notifications
  Future<void> disconnectRealtime() async {
    try {
      await _realtimeService.disconnect();
      debugPrint('[NotificationNotifier] Disconnected from real-time service');
    } catch (e) {
      debugPrint(
        '[NotificationNotifier] Error disconnecting from real-time: $e',
      );
    }
  }

  @override
  void dispose() {
    _restoredStatusTimer?.cancel();
    _realtimeSubscription?.cancel();
    super.dispose();
  }
}
