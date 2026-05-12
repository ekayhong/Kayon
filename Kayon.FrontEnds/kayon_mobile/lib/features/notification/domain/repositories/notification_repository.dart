library;

import '../../data/models/notification_page.dart';

abstract class NotificationRepository {
  Future<NotificationPage> getNotifications({
    int page = 1,
    int pageSize = 20,
    bool unreadOnly = false,
  });

  Future<int> getUnreadCount();
  Future<void> markAsRead(String id);
  Future<void> markAllAsRead();
  Future<void> registerDeviceToken({
    required String token,
    required String platform,
  });
  Future<void> unregisterDeviceToken(String token);
}
