import 'browser_notifications_stub.dart'
    if (dart.library.html) 'browser_notifications_web.dart';

Future<void> showBrowserNotification({
  required String title,
  required String body,
  String? icon,
}) {
  return showBrowserNotificationImpl(title: title, body: body, icon: icon);
}
