library;

enum NotificationActionKind { internal, external }

class NotificationAction {
  const NotificationAction._({
    required this.kind,
    this.route,
    this.arguments,
    this.uri,
  });

  factory NotificationAction.internal(String route, [Object? arguments]) {
    return NotificationAction._(
      kind: NotificationActionKind.internal,
      route: route,
      arguments: arguments,
    );
  }

  factory NotificationAction.external(Uri uri) {
    return NotificationAction._(
      kind: NotificationActionKind.external,
      uri: uri,
    );
  }

  final NotificationActionKind kind;
  final String? route;
  final Object? arguments;
  final Uri? uri;
}

class NotificationActionResolver {
  const NotificationActionResolver();

  static const Set<String> _directRoutes = {
    '/dashboard',
    '/transactions',
    '/settings',
    '/profile',
    '/properties',
    '/properties-sale',
    '/properties-rental',
    '/property-form',
    '/social/calendar',
  };

  static const Map<String, String> _routeAliases = {
    '/home': '/dashboard',
    '/transaction': '/transactions',
    '/transactions/list': '/transactions',
    '/property': '/properties',
    '/properties/list': '/properties',
    '/social': '/social/calendar',
  };

  NotificationAction? resolve(String rawValue) {
    final trimmed = rawValue.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    final uri = Uri.tryParse(trimmed);
    if (uri == null) {
      return null;
    }

    if (uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https')) {
      final maybeInternal = _resolveInternalRoute(
        uri.path,
        uri.queryParameters,
      );
      return maybeInternal ?? NotificationAction.external(uri);
    }

    if (uri.hasScheme && uri.scheme != 'kayon') {
      return null;
    }

    final routePath = _routePathFromUri(uri, trimmed);
    return _resolveInternalRoute(routePath, uri.queryParameters);
  }

  String _routePathFromUri(Uri uri, String rawValue) {
    if (uri.scheme == 'kayon' && uri.host.isNotEmpty && uri.path.isEmpty) {
      return '/${uri.host}';
    }

    if (uri.path.isNotEmpty) {
      return uri.path;
    }

    return rawValue.startsWith('/') ? rawValue : '/$rawValue';
  }

  NotificationAction? _resolveInternalRoute(
    String routePath,
    Map<String, String> query,
  ) {
    final normalizedPath = _normalizeRoutePath(routePath);

    if (_directRoutes.contains(normalizedPath)) {
      return NotificationAction.internal(normalizedPath);
    }

    if (normalizedPath == '/property-detail') {
      final propertyId =
          query['propertyId'] ?? query['id'] ?? query['property'];
      if (propertyId == null || propertyId.trim().isEmpty) {
        return null;
      }
      return NotificationAction.internal('/property-detail', propertyId.trim());
    }

    if (normalizedPath == '/social/multidiffusion') {
      final propertyId = query['propertyId'] ?? query['id'];
      if (propertyId == null || propertyId.trim().isEmpty) {
        return null;
      }

      return NotificationAction.internal('/social/multidiffusion', {
        'propertyId': propertyId.trim(),
        if ((query['propertyReference'] ?? '').trim().isNotEmpty)
          'propertyReference': query['propertyReference']!.trim(),
      });
    }

    if (normalizedPath == '/social/editor') {
      final propertyId = query['propertyId'] ?? query['id'];
      if (propertyId == null || propertyId.trim().isEmpty) {
        return null;
      }

      return NotificationAction.internal('/social/editor', {
        'propertyId': propertyId.trim(),
      });
    }

    return null;
  }

  String _normalizeRoutePath(String value) {
    var path = value.trim();
    if (path.isEmpty) {
      return '/dashboard';
    }

    if (!path.startsWith('/')) {
      path = '/$path';
    }

    if (path.length > 1 && path.endsWith('/')) {
      path = path.substring(0, path.length - 1);
    }

    return _routeAliases[path] ?? path;
  }
}
