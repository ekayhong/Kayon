/// API Configuration Constants
library;

class ApiConstants {
  // Docker API URL - change to your Docker host IP if needed
  // static const String baseUrl = 'http://10.0.0.222:5000/api';
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.0.222:8080',
  );
  static const String billingBaseUrl = String.fromEnvironment(
    'BILLING_BASE_URL',
    defaultValue: 'http://10.0.0.222:8081',
  );
  static const String documentsBaseUrl = String.fromEnvironment(
    'DOCUMENTS_BASE_URL',
    defaultValue: 'http://10.0.0.222:8083/api',
  );
  static const String socialBaseUrl = String.fromEnvironment(
    'SOCIAL_BASE_URL',
    defaultValue: 'http://10.0.0.222:8084/api',
  );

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

  static const String fcmWebVapidKey = 'REPLACE_ME_FIREBASE_VAPID_KEY';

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
  static const String stripePublishableKey =
      'pk_test_51Sygw91QqO3WkidbKdwOHTp7kz14Egc6EtRFMKiBJtmkZNUADu5s56wKBo8zt9NCVz945rq5FI89AfARw0rTbYYh00ZnR4lAHa';

  // Request timeout
  static const Duration timeout = Duration(seconds: 30);

  // Headers
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
}
