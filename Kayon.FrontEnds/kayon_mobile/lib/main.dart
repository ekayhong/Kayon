import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'dart:async';
// Platform-specific WebView implementations (not available on web)
import '_webview_init_stub.dart'
    if (dart.library.io) '_webview_init_native.dart'
    as webview_init;
import 'firebase_options.dart';
import 'core/di/service_locator.dart';
import 'core/services/firebase_messaging_service.dart';
import 'core/services/local_notifications_service.dart';
import 'app/app.dart';

void main() {
  runZonedGuarded(_main, (error, stack) {
    debugPrint('====== UNCAUGHT ZONE ERROR ======');
    debugPrint('$error');
    debugPrint('$stack');
    debugPrint('=================================');
  });
}

Future<void> _main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('[FlutterError] ${details.exceptionAsString()}');
    debugPrint('[FlutterError] ${details.stack}');
  };

  if (kIsWeb) {
    usePathUrlStrategy();
  }

  if (!kIsWeb) {
    webview_init.registerWebViewPlatform();
  }

  setupServiceLocator();

  try {
    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform);
  } catch (e) {
    debugPrint('[Firebase] initializeApp failed: $e');
  }

  try {
    await LocalNotificationsService.instance.initialize();
  } catch (e) {
    debugPrint('[LocalNotifications] init failed: $e');
  }

  // FCM init with timeout — on web, getToken() hangs indefinitely
  // when Firebase config is missing or invalid.
  try {
    await FirebaseMessagingService.instance.initialize()
        .timeout(const Duration(seconds: 10), onTimeout: () {
      debugPrint('[FCM] Global init timeout — continuing without FCM');
    });
  } catch (e) {
    debugPrint('[FCM] init failed: $e');
  }

  runApp(const ProviderScope(child: KayonApp()));
}
