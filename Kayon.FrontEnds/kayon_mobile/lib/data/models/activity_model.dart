import '../../domain/entities/activity_item.dart';

class ActivityModel {
  const ActivityModel({
    required this.id,
    required this.title,
    required this.time,
    required this.category,
  });

  final String id;
  final String title;
  final String time;
  final String category;

  ActivityItem toEntity() {
    return ActivityItem(id: id, title: title, time: time, category: category);
  }
}
