import 'confirmation_login_message.dart';
import 'confirmation_login_message_storage_stub.dart'
    if (dart.library.html) 'confirmation_login_message_storage_web.dart'
    as storage;

Future<void> saveConfirmationLoginMessage({
  required String message,
  required String type,
}) {
  return storage.saveConfirmationLoginMessage(message: message, type: type);
}

Future<ConfirmationLoginMessage?> readConfirmationLoginMessage() {
  return storage.readConfirmationLoginMessage();
}

Future<void> clearConfirmationLoginMessage() {
  return storage.clearConfirmationLoginMessage();
}
