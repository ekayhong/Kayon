/// API Configuration Constants
library;

import 'package:flutter/foundation.dart';

class ApiConstants {
  // Global overrides (all platforms)
  static const String _apiBaseUrlOverride = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );
  static const String _billingBaseUrlOverride = String.fromEnvironment(
    'BILLING_BASE_URL',
    defaultValue: '',
  );
  static const String _documentsBaseUrlOverride = String.fromEnvironment(
    'DOCUMENTS_BASE_URL',
    defaultValue: '',
  );
  static const String _socialBaseUrlOverride = String.fromEnvironment(
    'SOCIAL_BASE_URL',
    defaultValue: '',
  );

  // Per-platform overrides
  static const String _apiBaseUrlWeb = String.fromEnvironment(
    'API_BASE_URL_WEB',
    defaultValue: '',
  );
  static const String _apiBaseUrlAndroid = String.fromEnvironment(
    'API_BASE_URL_ANDROID',
    defaultValue: '',
  );
  static const String _apiBaseUrlIos = String.fromEnvironment(
    'API_BASE_URL_IOS',
    defaultValue: '',
  );

  static const String _billingBaseUrlWeb = String.fromEnvironment(
    'BILLING_BASE_URL_WEB',
    defaultValue: '',
  );
  static const String _billingBaseUrlAndroid = String.fromEnvironment(
    'BILLING_BASE_URL_ANDROID',
    defaultValue: '',
  );
  static const String _billingBaseUrlIos = String.fromEnvironment(
    'BILLING_BASE_URL_IOS',
    defaultValue: '',
  );

  static const String _documentsBaseUrlWeb = String.fromEnvironment(
    'DOCUMENTS_BASE_URL_WEB',
    defaultValue: '',
  );
  static const String _documentsBaseUrlAndroid = String.fromEnvironment(
    'DOCUMENTS_BASE_URL_ANDROID',
    defaultValue: '',
  );
  static const String _documentsBaseUrlIos = String.fromEnvironment(
    'DOCUMENTS_BASE_URL_IOS',
    defaultValue: '',
  );

  static const String _socialBaseUrlWeb = String.fromEnvironment(
    'SOCIAL_BASE_URL_WEB',
    defaultValue: '',
  );
  static const String _socialBaseUrlAndroid = String.fromEnvironment(
    'SOCIAL_BASE_URL_ANDROID',
    defaultValue: '',
  );
  static const String _socialBaseUrlIos = String.fromEnvironment(
    'SOCIAL_BASE_URL_IOS',
    defaultValue: '',
  );

  static String get baseUrl => _resolveBaseUrl(
    globalOverride: _apiBaseUrlOverride,
    webOverride: _apiBaseUrlWeb,
    androidOverride: _apiBaseUrlAndroid,
    iosOverride: _apiBaseUrlIos,
    webDefault: _webDefault(port: 8080),
    androidDefault: 'http://10.0.2.2:8080',
    iosDefault: 'http://localhost:8080',
    otherDefault: 'http://localhost:8080',
  );

  static String get billingBaseUrl => _resolveBaseUrl(
    globalOverride: _billingBaseUrlOverride,
    webOverride: _billingBaseUrlWeb,
    androidOverride: _billingBaseUrlAndroid,
    iosOverride: _billingBaseUrlIos,
    webDefault: _webDefault(port: 8081),
    androidDefault: 'http://10.0.2.2:8081',
    iosDefault: 'http://localhost:8081',
    otherDefault: 'http://localhost:8081',
  );

  static String get documentsBaseUrl => _resolveBaseUrl(
    globalOverride: _documentsBaseUrlOverride,
    webOverride: _documentsBaseUrlWeb,
    androidOverride: _documentsBaseUrlAndroid,
    iosOverride: _documentsBaseUrlIos,
    webDefault: _webDefault(port: 8083, suffix: '/api'),
    androidDefault: 'http://10.0.2.2:8083/api',
    iosDefault: 'http://localhost:8083/api',
    otherDefault: 'http://localhost:8083/api',
  );

  static String get socialBaseUrl => _resolveBaseUrl(
    globalOverride: _socialBaseUrlOverride,
    webOverride: _socialBaseUrlWeb,
    androidOverride: _socialBaseUrlAndroid,
    iosOverride: _socialBaseUrlIos,
    webDefault: _webDefault(port: 8084, suffix: '/api'),
    androidDefault: 'http://10.0.2.2:8084/api',
    iosDefault: 'http://localhost:8084/api',
    otherDefault: 'http://localhost:8084/api',
  );

  static String _resolveBaseUrl({
    required String globalOverride,
    required String webOverride,
    required String androidOverride,
    required String iosOverride,
    required String webDefault,
    required String androidDefault,
    required String iosDefault,
    required String otherDefault,
  }) {
    final global = globalOverride.trim();
    if (global.isNotEmpty) return global;

    if (kIsWeb) {
      final web = webOverride.trim();
      return web.isNotEmpty ? web : webDefault;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        final android = androidOverride.trim();
        return android.isNotEmpty ? android : androidDefault;
      case TargetPlatform.iOS:
        final ios = iosOverride.trim();
        return ios.isNotEmpty ? ios : iosDefault;
      default:
        return otherDefault;
    }
  }

  static String _webDefault({required int port, String suffix = ''}) {
    final origin = Uri.base;
    final scheme = origin.scheme == 'https' ? 'https' : 'http';
    final host = origin.host.isNotEmpty ? origin.host : 'localhost';
    return '$scheme://$host:$port$suffix';
  }

  // Auth endpoints
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String refreshTokenEndpoint = '/auth/refresh';

  // Property endpoints
  static const String propertiesEndpoint = '/properties';

  // Media endpoints
  static const String mediaEndpoint = '/media';

  // User endpoints
  static const String usersEndpoint = '/users';

  // Contacts endpoints
  static const String contactsEndpoint = '/contacts';

  // Notifications endpoints
  static const String notificationsEndpoint = '/notifications';
  static const String notificationsUnreadCountEndpoint =
      '/notifications/unread-count';
  static const String notificationsDevicesEndpoint = '/notifications/devices';

  // User table preferences endpoints
  static const String userTablePreferencesEndpoint = '/user-table-preferences';

  // Documents endpoints
  static const String documentTemplatesEndpoint = '/documents/templates';
  static const String documentGenerateEndpoint = '/documents/generate';

  static const String _notificationsHubUrlOverride = String.fromEnvironment(
    'NOTIFICATIONS_HUB_URL',
    defaultValue: '',
  );

  static String get notificationsHubUrl {
    final override = _notificationsHubUrlOverride.trim();
    if (override.isNotEmpty) {
      return override;
    }

    final api = baseUrl.trim();
    final uri = Uri.parse(api);
    final segments = List<String>.from(uri.pathSegments);

    if (segments.isNotEmpty && segments.last.toLowerCase() == 'api') {
      segments.removeLast();
    }

    return uri
        .replace(pathSegments: <String>[...segments, 'hubs', 'notifications'])
        .toString();
  }

  static const String fcmWebVapidKey = String.fromEnvironment(
    'FCM_WEB_VAPID_KEY',
    defaultValue: 'REPLACE_ME_FIREBASE_VAPID_KEY',
  );

  // Billing endpoints
  static const String plansEndpoint = '/billing/plans';
  static const String subscriptionsEndpoint = '/billing/subscriptions';
  static const String paymentsEndpoint = '/billing/payments';

  // Social endpoints
  static const String socialHealthEndpoint = '/health';
  static const String socialFeedEndpoint = '/social/feed';
  static const String socialAdminPingEndpoint = '/social/admin/ping';

  // Social business endpoints
  static const String socialSnapshotEndpoint = '/social/snapshot';
  static const String socialGenerateContentEndpoint =
      '/social/content/generate';
  static const String socialScheduleEndpoint = '/social/plans/schedule';
  static const String socialPublishNowEndpoint = '/social/plans/publish-now';
  static const String socialCalendarEndpoint = '/social/calendar';

  // Social — Facebook config endpoints
  static const String socialFacebookConfigEndpoint = '/social/facebook/config';
  static const String socialFacebookOAuthUrlEndpoint =
      '/social/facebook/oauth/url';
  static const String socialFacebookOAuthExchangeEndpoint =
      '/social/facebook/oauth/exchange';
  static const String socialFacebookTestPublishEndpoint =
      '/social/facebook/test-publish';
  static const String socialFacebookPermissionsEndpoint =
      '/social/facebook/check-permissions';

  // Stripe
  static const String stripePublishableKey = String.fromEnvironment(
    'STRIPE_PUBLISHABLE_KEY',
    defaultValue:
        'pk_live_51TK7FNF1hvsYdS1EFJPQqwZMd10s3f4OQ3on2oXpROXIXUczDbctSlCrfrefIHBZKYZ7Fs7zvd06H7sgVPnzlfCr00gvcq8pOr',
  );

  // Request timeout
  static const Duration timeout = Duration(seconds: 30);

  // Notifications endpoints can be slower on cold backends/proxies.
  static const Duration notificationsConnectTimeout = Duration(seconds: 45);
  static const Duration notificationsReceiveTimeout = Duration(seconds: 45);

  // Headers
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
}
