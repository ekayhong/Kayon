import '../entities/notification_item.dart';
import '../repositories/notification_repository.dart';

class GetNotifications {
  GetNotifications(this._repository);

  final NotificationRepository _repository;

  Future<List<NotificationItem>> call() => _repository.fetchNotifications();
}
