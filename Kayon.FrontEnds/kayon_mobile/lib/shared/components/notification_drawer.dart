/// Notification Drawer Component
/// Displays list of notifications with actions
library;

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../../features/notification/data/models/app_notification_model.dart';
import '../../features/notification/presentation/notifiers/notification_notifier.dart';

class NotificationDrawer extends StatefulWidget {
  const NotificationDrawer({super.key});

  @override
  State<NotificationDrawer> createState() => _NotificationDrawerState();
}

class _NotificationDrawerState extends State<NotificationDrawer> {
  late final NotificationNotifier _notifier;

  @override
  void initState() {
    super.initState();
    _notifier = GetIt.instance<NotificationNotifier>();
    _notifier.addListener(_onNotificationStateChanged);

    // Load notifications on init
    Future.microtask(() {
      _notifier.loadNotifications(refresh: true);
      _notifier.connectRealtime();
    });
  }

  @override
  void dispose() {
    _notifier.removeListener(_onNotificationStateChanged);
    super.dispose();
  }

  void _onNotificationStateChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifications = _notifier.notifications;
    final unreadCount = _notifier.unreadCount;
    final isLoading = _notifier.isLoading;
    final networkStatus = _notifier.networkStatus;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Notifications',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        if (unreadCount > 0)
                          Text(
                            '$unreadCount non lu${unreadCount > 1 ? 's' : ''}',
                            style: Theme.of(
                              context,
                            ).textTheme.bodySmall?.copyWith(color: Colors.blue),
                          ),
                      ],
                    ),
                    if (unreadCount > 0)
                      TextButton.icon(
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('Tout marquer lu'),
                        onPressed: () => _notifier.markAllAsRead(),
                      ),
                  ],
                ),
              ),
              const Divider(),
              if (networkStatus != NotificationNetworkStatus.idle)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: _NotificationNetworkStatusBanner(
                    status: networkStatus,
                    onRetry: () {
                      _notifier.loadNotifications(refresh: true);
                      _notifier.loadUnreadCount();
                    },
                  ),
                ),
              // List
              Expanded(
                child: isLoading && notifications.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : notifications.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(
                              Icons.notifications_off_outlined,
                              size: 64,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Aucune notification',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () =>
                            _notifier.loadNotifications(refresh: true),
                        child: ListView.builder(
                          controller: scrollController,
                          itemCount: notifications.length + 1,
                          itemBuilder: (context, index) {
                            if (index == notifications.length) {
                              // Load more indicator
                              if (_notifier.hasMore) {
                                return Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Center(
                                    child: TextButton(
                                      onPressed: () => _notifier.loadMore(),
                                      child: const Text('Charger plus'),
                                    ),
                                  ),
                                );
                              }
                              return const SizedBox(height: 16);
                            }

                            final notification = notifications[index];
                            return _NotificationTile(
                              notification: notification,
                              onRead: () =>
                                  _notifier.markAsRead(notification.id),
                            );
                          },
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NotificationNetworkStatusBanner extends StatelessWidget {
  final NotificationNetworkStatus status;
  final VoidCallback onRetry;

  const _NotificationNetworkStatusBanner({
    required this.status,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color color;
    String message;

    switch (status) {
      case NotificationNetworkStatus.loading:
        icon = Icons.sync;
        color = Colors.blue;
        message = 'Connexion au service de notifications...';
        break;
      case NotificationNetworkStatus.unavailable:
        icon = Icons.wifi_off;
        color = Colors.red;
        message = 'Service notifications indisponible';
        break;
      case NotificationNetworkStatus.restored:
        icon = Icons.cloud_done;
        color = Colors.green;
        message = 'Service notifications retabli';
        break;
      case NotificationNetworkStatus.idle:
        return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
          ),
          if (status == NotificationNetworkStatus.unavailable)
            TextButton(onPressed: onRetry, child: const Text('Reessayer')),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onRead;

  const _NotificationTile({required this.notification, required this.onRead});

  IconData _getIconForType(NotificationType type) {
    switch (type) {
      case NotificationType.error:
        return Icons.error_outline;
      case NotificationType.warning:
        return Icons.warning_amber_outlined;
      case NotificationType.success:
        return Icons.check_circle_outline;
      case NotificationType.info:
        return Icons.info_outline;
    }
  }

  Color _getColorForType(NotificationType type) {
    switch (type) {
      case NotificationType.error:
        return Colors.red;
      case NotificationType.warning:
        return Colors.orange;
      case NotificationType.success:
        return Colors.green;
      case NotificationType.info:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColorForType(notification.type);
    final icon = _getIconForType(notification.type);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: notification.isRead
            ? Colors.transparent
            : color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: notification.isRead
              ? Colors.grey.withValues(alpha: 0.2)
              : color.withValues(alpha: 0.3),
        ),
      ),
      child: ListTile(
        key: Key(notification.id),
        leading: Icon(
          icon,
          color: notification.isRead ? Colors.grey : color,
          size: 28,
        ),
        title: Text(
          notification.title,
          style: TextStyle(
            fontWeight: notification.isRead
                ? FontWeight.normal
                : FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(notification.message),
            const SizedBox(height: 4),
            Text(
              _formatDate(notification.createdAt),
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
        trailing: notification.isRead
            ? null
            : IconButton(
                icon: const Icon(Icons.mark_email_read_outlined),
                tooltip: 'Marquer comme lu',
                onPressed: onRead,
                color: color,
              ),
        isThreeLine: true,
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) {
      return 'À l\'instant';
    } else if (difference.inHours < 1) {
      return 'Il y a ${difference.inMinutes} min';
    } else if (difference.inDays < 1) {
      return 'Il y a ${difference.inHours} h';
    } else if (difference.inDays < 7) {
      return 'Il y a ${difference.inDays} jour${difference.inDays > 1 ? 's' : ''}';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
