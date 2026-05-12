/// Notification Model
/// Defines notification structure
library;

class AppNotification {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final bool isRead;
  final DateTime createdAt;
  final String? actionUrl;
  final String userId;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    this.isRead = false,
    required this.createdAt,
    this.actionUrl,
    required this.userId,
  });

  AppNotification copyWith({
    String? id,
    String? title,
    String? message,
    NotificationType? type,
    bool? isRead,
    DateTime? createdAt,
    String? actionUrl,
    String? userId,
  }) {
    return AppNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      actionUrl: actionUrl ?? this.actionUrl,
      userId: userId ?? this.userId,
    );
  }

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final typeValue = (json['type'] ?? json['Type'] ?? 'info').toString();
    final createdValue =
        (json['createdAtUtc'] ??
                json['CreatedAtUtc'] ??
                json['createdAt'] ??
                json['CreatedAt'])
            ?.toString();

    return AppNotification(
      id: (json['id'] ?? json['Id'] ?? '').toString(),
      title: (json['title'] ?? json['Title'] ?? '').toString(),
      message: (json['message'] ?? json['Message'] ?? '').toString(),
      type: NotificationTypeExtension.fromValue(typeValue),
      isRead: (json['isRead'] ?? json['IsRead'] ?? false) as bool,
      createdAt: DateTime.parse(
        createdValue ?? DateTime.now().toIso8601String(),
      ),
      actionUrl: json['actionUrl'] as String?,
      userId: (json['userId'] ?? json['UserId'] ?? '').toString(),
    );
  }
}

enum NotificationType { info, warning, error, success }

extension NotificationTypeExtension on NotificationType {
  static NotificationType fromValue(String value) {
    switch (value.toLowerCase()) {
      case 'warning':
        return NotificationType.warning;
      case 'error':
        return NotificationType.error;
      case 'success':
        return NotificationType.success;
      default:
        return NotificationType.info;
    }
  }
}
