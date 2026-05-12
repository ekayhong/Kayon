library;

import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import '../constants/api_constants.dart';
import 'browser_notifications.dart';
import '../../features/notification/domain/repositories/notification_repository.dart';
import '../../features/notification/presentation/notifiers/notification_notifier.dart';
import 'local_notifications_service.dart';
import 'token_service.dart';

/// Top-level function for handling background messages
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('[FCM Background] Message received: ${message.messageId}');
  debugPrint('[FCM Background] Title: ${message.notification?.title}');
  debugPrint('[FCM Background] Body: ${message.notification?.body}');
  debugPrint('[FCM Background] Data: ${message.data}');
}

class FirebaseMessagingService {
  FirebaseMessagingService._();

  static final FirebaseMessagingService instance = FirebaseMessagingService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  String? _fcmToken;

  String? get fcmToken => _fcmToken;

  /// Initialize Firebase Messaging
  Future<void> initialize() async {
    if (kIsWeb) {
      debugPrint('[FCM] Web platform detected');
      await _initializeWeb();
    } else if (Platform.isAndroid || Platform.isIOS) {
      debugPrint('[FCM] Mobile platform detected');
      await _initializeMobile();
    }
  }

  /// Web init wrapped with a timeout — on web, requestPermission() or
  /// getToken() hangs indefinitely when Firebase config is missing/invalid.
  Future<void> _initializeWeb() async {
    try {
      await _initializeWebInternal().timeout(
        const Duration(seconds: 8),
        onTimeout: () {
          debugPrint('[FCM Web] Initialization timed out — skipping. '
              'Check FIREBASE_WEB_API_KEY and FIREBASE_WEB_APP_ID are set.');
        },
      );
    } catch (e) {
      debugPrint('[FCM Web] Error initializing: $e');
    }
  }

  Future<void> _initializeWebInternal() async {
    final settings = await _requestPermission();
    if (settings.authorizationStatus != AuthorizationStatus.authorized &&
        settings.authorizationStatus != AuthorizationStatus.provisional) {
      debugPrint('[FCM Web] Notification permission denied');
      return;
    }

    final vapidKey = ApiConstants.fcmWebVapidKey.trim();
    if (vapidKey.isEmpty || vapidKey.startsWith('REPLACE_ME_')) {
      debugPrint('[FCM Web] Missing VAPID key, token registration skipped');
      return;
    }

    final token = await _messaging.getToken(vapidKey: vapidKey);
    if (token != null && token.isNotEmpty) {
      _fcmToken = token;
      debugPrint('[FCM Web] Token registered');
      await _registerTokenWithBackend(token, 'web');
    } else {
      debugPrint('[FCM Web] Empty token received');
    }

    _messaging.onTokenRefresh.listen((newToken) {
      _fcmToken = newToken;
      debugPrint('[FCM Web] Token refreshed');
      _registerTokenWithBackend(newToken, 'web');
    });

    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);
  }

  Future<void> _initializeMobile() async {
    try {
      final settings = await _requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        debugPrint('[FCM] Notification permission denied');
        return;
      }

      debugPrint('[FCM] Permission granted');

      final token = await _messaging.getToken();
      if (token != null) {
        _fcmToken = token;
        debugPrint('[FCM Mobile] Token: $token');
        await _registerTokenWithBackend(
          token,
          Platform.isAndroid ? 'android' : 'ios',
        );
      }

      _messaging.onTokenRefresh.listen((newToken) {
        _fcmToken = newToken;
        debugPrint('[FCM Mobile] Token refreshed: $newToken');
        _registerTokenWithBackend(
          newToken,
          Platform.isAndroid ? 'android' : 'ios',
        );
      });

      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
      FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

      final initialMessage = await _messaging.getInitialMessage();
      if (initialMessage != null) {
        debugPrint('[FCM] App opened from terminated state');
        _handleNotificationTap(initialMessage);
      }
    } catch (e) {
      debugPrint('[FCM Mobile] Error initializing: $e');
    }
  }

  Future<NotificationSettings> _requestPermission() async {
    return await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    debugPrint('[FCM Foreground] Message received: ${message.messageId}');
    final title = message.notification?.title ?? 'Nouvelle notification';
    final body = message.notification?.body ?? '';

    if (kIsWeb) {
      await showBrowserNotification(title: title, body: body);
    } else {
      await LocalNotificationsService.instance.show(title: title, body: body);
    }
    await _refreshUnreadCountIfPossible();
  }

  void _handleNotificationTap(RemoteMessage message) {
    debugPrint('[FCM] Notification tapped: ${message.messageId}');
    final actionUrl = message.data['actionUrl'] as String?;
    final type = message.data['type'] as String?;
    debugPrint('[FCM] Action URL: $actionUrl, Type: $type');
  }

  Future<void> _registerTokenWithBackend(String token, String platform) async {
    try {
      final accessToken = await TokenService.getAccessToken();
      if (accessToken == null || accessToken.isEmpty) {
        debugPrint('[FCM] User not authenticated, skipping token registration');
        return;
      }

      if (!GetIt.instance.isRegistered<NotificationRepository>()) {
        debugPrint('[FCM] NotificationRepository not registered yet, skipping');
        return;
      }

      final repository = GetIt.instance<NotificationRepository>();
      await repository.registerDeviceToken(token: token, platform: platform);
      debugPrint('[FCM] Token registered with backend successfully');
    } catch (e) {
      debugPrint('[FCM] Error registering token with backend: $e');
    }
  }

  Future<void> _refreshUnreadCountIfPossible() async {
    try {
      final accessToken = await TokenService.getAccessToken();
      if (accessToken == null || accessToken.isEmpty) return;
      if (!GetIt.instance.isRegistered<NotificationNotifier>()) return;
      await GetIt.instance<NotificationNotifier>().refreshUnreadCount();
    } catch (e) {
      debugPrint('[FCM] Error refreshing unread count after push: $e');
    }
  }

  Future<void> registerCurrentTokenIfAuthenticated() async {
    final token = _fcmToken ?? await _messaging.getToken();
    if (token == null || token.isEmpty) return;
    _fcmToken = token;
    await _registerTokenWithBackend(
      token,
      kIsWeb ? 'web' : (Platform.isAndroid ? 'android' : 'ios'),
    );
  }

  Future<void> unregisterToken() async {
    if (_fcmToken == null) return;
    try {
      final repository = GetIt.instance<NotificationRepository>();
      await repository.unregisterDeviceToken(_fcmToken!);
      debugPrint('[FCM] Token unregistered from backend');
    } catch (e) {
      debugPrint('[FCM] Error unregistering token: $e');
    }
  }

  Future<void> deleteToken() async {
    try {
      await _messaging.deleteToken();
      _fcmToken = null;
      debugPrint('[FCM] Token deleted');
    } catch (e) {
      debugPrint('[FCM] Error deleting token: $e');
    }
  }
}
