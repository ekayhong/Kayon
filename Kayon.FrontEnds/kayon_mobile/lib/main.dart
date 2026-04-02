import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
// Platform-specific WebView implementations (not available on web)
import '_webview_init_stub.dart'
    if (dart.library.io) '_webview_init_native.dart'
    as webview_init;
import 'firebase_options.dart';
import 'core/di/service_locator.dart';
import 'core/services/firebase_messaging_service.dart';
import 'core/services/local_notifications_service.dart';
import 'app/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Capture URI BEFORE usePathUrlStrategy() rewrites Uri.base
  final initialUri = kIsWeb ? Uri.base : null;

  if (kIsWeb) {
    usePathUrlStrategy();
  }

  // Explicit WebView platform registration (native only — not available on web)
  if (!kIsWeb) {
    webview_init.registerWebViewPlatform();
  }

  // Setup dependency injection FIRST
  setupServiceLocator();

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize local notifications
  await LocalNotificationsService.instance.initialize();

  // Initialize Firebase Messaging
  await FirebaseMessagingService.instance.initialize();

  runApp(ProviderScope(child: KayonApp(initialUri: initialUri)));
}
