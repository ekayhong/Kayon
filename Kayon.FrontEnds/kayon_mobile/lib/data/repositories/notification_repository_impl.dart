import '../../domain/entities/notification_item.dart';
import '../../domain/repositories/notification_repository.dart';
import '../demo/demo_data.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  @override
  Future<List<NotificationItem>> fetchNotifications() async {
    return DemoData.notifications.map((item) => item.toEntity()).toList();
  }
}
