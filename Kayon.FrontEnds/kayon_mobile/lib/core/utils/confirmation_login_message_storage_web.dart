import 'package:web/web.dart' as web;

import 'confirmation_login_message.dart';

const _messageKey = 'kayon.confirmation_login_message';
const _typeKey = 'kayon.confirmation_login_type';

Future<void> saveConfirmationLoginMessage({
  required String message,
  required String type,
}) async {
  web.window.sessionStorage.setItem(_messageKey, message);
  web.window.sessionStorage.setItem(_typeKey, type);
}

Future<ConfirmationLoginMessage?> readConfirmationLoginMessage() async {
  final message = web.window.sessionStorage.getItem(_messageKey)?.trim();
  if (message == null || message.isEmpty) return null;

  final type = web.window.sessionStorage.getItem(_typeKey)?.trim();
  return ConfirmationLoginMessage(message: message, type: type ?? 'success');
}

Future<void> clearConfirmationLoginMessage() async {
  web.window.sessionStorage.removeItem(_messageKey);
  web.window.sessionStorage.removeItem(_typeKey);
}
