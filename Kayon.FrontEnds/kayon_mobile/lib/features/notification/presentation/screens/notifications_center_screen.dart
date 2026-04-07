library;

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/app_notification_model.dart';
import '../services/notification_action_resolver.dart';
import '../notifiers/notification_notifier.dart';

class NotificationsCenterScreen extends StatefulWidget {
  const NotificationsCenterScreen({super.key, this.showAppBar = true});

  final bool showAppBar;

  @override
  State<NotificationsCenterScreen> createState() =>
      _NotificationsCenterScreenState();
}

class _NotificationsCenterScreenState extends State<NotificationsCenterScreen> {
  late final NotificationNotifier _notifier;

  @override
  void initState() {
    super.initState();
    _notifier = GetIt.instance<NotificationNotifier>();
    _notifier.addListener(_onStateChanged);

    Future.microtask(() async {
      await _notifier.loadNotifications(refresh: true);
      await _notifier.connectRealtime();
    });
  }

  @override
  void dispose() {
    _notifier.removeListener(_onStateChanged);
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Breakpoints.isDesktop(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: widget.showAppBar
          ? AppBar(
              title: const Text('Notifications'),
              actions: [
                if (_notifier.unreadCount > 0)
                  TextButton.icon(
                    onPressed: _notifier.markAllAsRead,
                    icon: const Icon(Icons.done_all_outlined),
                    label: const Text('Tout lire'),
                  ),
                const SizedBox(width: 8),
              ],
            )
          : null,
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: isDesktop ? 980 : 720),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 24 : 16,
              vertical: isDesktop ? 20 : 12,
            ),
            child: _NotificationCenterContent(notifier: _notifier),
          ),
        ),
      ),
    );
  }
}

enum _NotificationFilter { all, unread, info, warning, error, success }

class _NotificationCenterContent extends StatefulWidget {
  const _NotificationCenterContent({required this.notifier});

  final NotificationNotifier notifier;

  @override
  State<_NotificationCenterContent> createState() =>
      _NotificationCenterContentState();
}

class _NotificationCenterContentState
    extends State<_NotificationCenterContent> {
  _NotificationFilter _activeFilter = _NotificationFilter.all;
  final NotificationActionResolver _actionResolver =
      const NotificationActionResolver();

  NotificationNotifier get notifier => widget.notifier;

  List<AppNotification> _applyFilter(List<AppNotification> input) {
    switch (_activeFilter) {
      case _NotificationFilter.all:
        return input;
      case _NotificationFilter.unread:
        return input.where((n) => !n.isRead).toList();
      case _NotificationFilter.info:
        return input.where((n) => n.type == NotificationType.info).toList();
      case _NotificationFilter.warning:
        return input.where((n) => n.type == NotificationType.warning).toList();
      case _NotificationFilter.error:
        return input.where((n) => n.type == NotificationType.error).toList();
      case _NotificationFilter.success:
        return input.where((n) => n.type == NotificationType.success).toList();
    }
  }

  List<_NotificationDayGroup> _groupByDay(List<AppNotification> items) {
    final grouped = <DateTime, List<AppNotification>>{};
    for (final item in items) {
      final key = DateTime(
        item.createdAt.year,
        item.createdAt.month,
        item.createdAt.day,
      );
      grouped.putIfAbsent(key, () => <AppNotification>[]).add(item);
    }

    final keys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return keys
        .map(
          (k) => _NotificationDayGroup(
            label: _dayLabelFor(k),
            notifications: grouped[k]!
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
          ),
        )
        .toList();
  }

  String _dayLabelFor(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    if (date == today) {
      return 'Aujourd\'hui';
    }

    if (date == yesterday) {
      return 'Hier';
    }

    final difference = today.difference(date).inDays;
    if (difference < 7) {
      return 'Cette semaine';
    }

    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _handleNotificationTap(AppNotification notification) async {
    if (!notification.isRead) {
      await notifier.markAsRead(notification.id);
    }

    final actionUrl = notification.actionUrl;
    if (actionUrl == null || actionUrl.trim().isEmpty || !mounted) {
      return;
    }

    final action = _actionResolver.resolve(actionUrl.trim());
    if (action == null) {
      _showMessage('Action non disponible pour cette notification');
      return;
    }

    if (action.kind == NotificationActionKind.external) {
      final opened = await launchUrl(
        action.uri!,
        mode: LaunchMode.platformDefault,
      );
      if (!opened && mounted) {
        _showMessage('Impossible d\'ouvrir ce lien');
      }
      return;
    }

    if (!mounted || action.route == null) {
      return;
    }

    try {
      await Navigator.of(
        context,
      ).pushNamed(action.route!, arguments: action.arguments);
    } catch (_) {
      _showMessage('Action non disponible pour cette notification');
    }
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final notifications = _applyFilter(notifier.notifications);
    final groups = _groupByDay(notifications);
    final isLoading = notifier.isLoading;
    final unreadCount = notifier.unreadCount;
    final networkStatus = notifier.networkStatus;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _NotificationHero(unreadCount: unreadCount),
        const SizedBox(height: 12),
        _NotificationFilters(
          selected: _activeFilter,
          onChanged: (value) => setState(() => _activeFilter = value),
        ),
        const SizedBox(height: 10),
        if (networkStatus != NotificationNetworkStatus.idle)
          _NotificationNetworkBanner(
            status: networkStatus,
            onRetry: () async {
              await notifier.loadNotifications(refresh: true);
              await notifier.loadUnreadCount();
            },
          ),
        if (networkStatus != NotificationNetworkStatus.idle)
          const SizedBox(height: 12),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: isLoading && notifications.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : notifications.isEmpty
                ? const _NotificationEmptyState()
                : RefreshIndicator(
                    onRefresh: () => notifier.loadNotifications(refresh: true),
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      itemCount: groups.length + 1,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        if (index == groups.length) {
                          if (notifier.hasMore) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Center(
                                child: FilledButton.tonalIcon(
                                  onPressed: notifier.loadMore,
                                  icon: const Icon(Icons.expand_more),
                                  label: const Text('Charger plus'),
                                ),
                              ),
                            );
                          }
                          return const SizedBox(height: 4);
                        }

                        final group = groups[index];
                        return _NotificationDaySection(
                          label: group.label,
                          children: group.notifications
                              .map(
                                (notification) => _NotificationCard(
                                  notification: notification,
                                  onRead: () =>
                                      notifier.markAsRead(notification.id),
                                  onTap: () =>
                                      _handleNotificationTap(notification),
                                ),
                              )
                              .toList(),
                        );
                      },
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _NotificationDayGroup {
  const _NotificationDayGroup({
    required this.label,
    required this.notifications,
  });

  final String label;
  final List<AppNotification> notifications;
}

class _NotificationFilters extends StatelessWidget {
  const _NotificationFilters({required this.selected, required this.onChanged});

  final _NotificationFilter selected;
  final ValueChanged<_NotificationFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _FilterChipItem(
          label: 'Toutes',
          selected: selected == _NotificationFilter.all,
          onTap: () => onChanged(_NotificationFilter.all),
        ),
        _FilterChipItem(
          label: 'Non lues',
          selected: selected == _NotificationFilter.unread,
          onTap: () => onChanged(_NotificationFilter.unread),
        ),
        _FilterChipItem(
          label: 'Info',
          selected: selected == _NotificationFilter.info,
          onTap: () => onChanged(_NotificationFilter.info),
        ),
        _FilterChipItem(
          label: 'Alerte',
          selected: selected == _NotificationFilter.warning,
          onTap: () => onChanged(_NotificationFilter.warning),
        ),
        _FilterChipItem(
          label: 'Erreur',
          selected: selected == _NotificationFilter.error,
          onTap: () => onChanged(_NotificationFilter.error),
        ),
        _FilterChipItem(
          label: 'Succes',
          selected: selected == _NotificationFilter.success,
          onTap: () => onChanged(_NotificationFilter.success),
        ),
      ],
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.deepBlue.withValues(alpha: 0.16),
      side: BorderSide(color: selected ? AppColors.deepBlue : AppColors.border),
      labelStyle: TextStyle(
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        color: selected ? AppColors.deepBlue : AppColors.slate,
      ),
      showCheckmark: false,
    );
  }
}

class _NotificationDaySection extends StatelessWidget {
  const _NotificationDaySection({required this.label, required this.children});

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

class _NotificationHero extends StatelessWidget {
  const _NotificationHero({required this.unreadCount});

  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            AppColors.deepBlue.withValues(alpha: 0.12),
            AppColors.deepBlue.withValues(alpha: 0.03),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: AppColors.deepBlue.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.deepBlue.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.notifications_active_outlined),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Centre de notifications',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  unreadCount == 0
                      ? 'Vous etes a jour.'
                      : '$unreadCount notification${unreadCount > 1 ? 's' : ''} non lue${unreadCount > 1 ? 's' : ''}.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationNetworkBanner extends StatelessWidget {
  const _NotificationNetworkBanner({
    required this.status,
    required this.onRetry,
  });

  final NotificationNetworkStatus status;
  final VoidCallback onRetry;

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
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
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

class _NotificationEmptyState extends StatelessWidget {
  const _NotificationEmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.deepBlue.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.notifications_none, size: 36),
            ),
            const SizedBox(height: 14),
            Text(
              'Aucune notification',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              'Les nouvelles activites importantes apparaitront ici.',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.notification,
    required this.onRead,
    required this.onTap,
  });

  final AppNotification notification;
  final VoidCallback onRead;
  final VoidCallback onTap;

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
        return AppColors.deepBlue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColorForType(notification.type);
    final icon = _getIconForType(notification.type);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: notification.isRead
            ? Colors.transparent
            : color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: notification.isRead
              ? AppColors.border
              : color.withValues(alpha: 0.28),
        ),
      ),
      child: ListTile(
        key: Key(notification.id),
        contentPadding: const EdgeInsets.fromLTRB(12, 8, 10, 8),
        onTap: onTap,
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: notification.isRead ? AppColors.textSecondary : color,
            size: 22,
          ),
        ),
        title: Text(
          notification.title,
          style: TextStyle(
            fontWeight: notification.isRead ? FontWeight.w500 : FontWeight.w700,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(notification.message),
            const SizedBox(height: 6),
            Text(
              _formatDate(notification.createdAt),
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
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
      return 'A l\'instant';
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
