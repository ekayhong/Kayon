// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter
import 'dart:html' as html;

Future<void> showBrowserNotificationImpl({
  required String title,
  required String body,
  String? icon,
}) async {
  if (!html.Notification.supported) {
    return;
  }

  var permission = html.Notification.permission;
  if (permission != 'granted') {
    permission = await html.Notification.requestPermission();
  }

  if (permission != 'granted') {
    return;
  }

  final notification = html.Notification(
    title,
    body: body,
    icon: icon ?? '/icons/Icon-192.png',
  );

  notification.onClick.listen((_) {
    html.window.focus();
    notification.close();
  });
}
