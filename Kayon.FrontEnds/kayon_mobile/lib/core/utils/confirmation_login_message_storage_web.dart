import 'dart:html' as html;

import 'confirmation_login_message.dart';

const _messageKey = 'kayon.confirmation_login_message';
const _typeKey = 'kayon.confirmation_login_type';

Future<void> saveConfirmationLoginMessage({
  required String message,
  required String type,
}) async {
  html.window.sessionStorage[_messageKey] = message;
  html.window.sessionStorage[_typeKey] = type;
}

Future<ConfirmationLoginMessage?> readConfirmationLoginMessage() async {
  final message = html.window.sessionStorage[_messageKey]?.trim();
  if (message == null || message.isEmpty) return null;

  final type = html.window.sessionStorage[_typeKey]?.trim();
  return ConfirmationLoginMessage(message: message, type: type ?? 'success');
}

Future<void> clearConfirmationLoginMessage() async {
  html.window.sessionStorage.remove(_messageKey);
  html.window.sessionStorage.remove(_typeKey);
}
