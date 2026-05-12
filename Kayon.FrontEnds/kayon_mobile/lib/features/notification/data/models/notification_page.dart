library;

import 'app_notification_model.dart';

class NotificationPage {
  final List<AppNotification> items;
  final int totalCount;
  final int page;
  final int pageSize;

  const NotificationPage({
    required this.items,
    required this.totalCount,
    required this.page,
    required this.pageSize,
  });
}
