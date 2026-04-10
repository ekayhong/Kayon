import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kayon_mobile/features/notification/data/models/app_notification_model.dart';
import 'package:kayon_mobile/features/notification/presentation/services/notification_action_resolver.dart';

void main() {
  testWidgets('navigates to internal route from mock notification actionUrl', (
    WidgetTester tester,
  ) async {
    final mockNotification = AppNotification(
      id: 'notif-1',
      title: 'Mock',
      message: 'Mock message',
      type: NotificationType.info,
      createdAt: DateTime(2026, 4, 7, 10),
      actionUrl: '/property-detail?propertyId=prop-42',
      userId: 'user-1',
    );

    await tester.pumpWidget(
      MaterialApp(
        routes: {
          '/': (_) => _MockNotificationHost(notification: mockNotification),
        },
        onGenerateRoute: (settings) {
          if (settings.name == '/property-detail') {
            return MaterialPageRoute(
              builder: (_) => Scaffold(
                body: Text('property:${settings.arguments as String}'),
              ),
            );
          }
          return null;
        },
      ),
    );

    await tester.tap(find.text('Mock'));
    await tester.pumpAndSettle();

    expect(find.text('property:prop-42'), findsOneWidget);
  });
}

class _MockNotificationHost extends StatelessWidget {
  const _MockNotificationHost({required this.notification});

  final AppNotification notification;

  @override
  Widget build(BuildContext context) {
    const resolver = NotificationActionResolver();

    return Scaffold(
      body: Center(
        child: ListTile(
          title: Text(notification.title),
          onTap: () {
            final action = resolver.resolve(notification.actionUrl ?? '');
            if (action == null || action.route == null) {
              return;
            }
            Navigator.of(
              context,
            ).pushNamed(action.route!, arguments: action.arguments);
          },
        ),
      ),
    );
  }
}
