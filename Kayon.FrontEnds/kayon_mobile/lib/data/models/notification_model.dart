import '../../domain/entities/notification_item.dart';

class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.title,
    required this.time,
  });

  final String id;
  final String title;
  final String time;

  NotificationItem toEntity() {
    return NotificationItem(id: id, title: title, time: time);
  }
}
