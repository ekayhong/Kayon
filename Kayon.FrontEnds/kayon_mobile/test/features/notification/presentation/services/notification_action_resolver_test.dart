import 'package:flutter_test/flutter_test.dart';
import 'package:kayon_mobile/features/notification/presentation/services/notification_action_resolver.dart';

void main() {
  group('NotificationActionResolver', () {
    const resolver = NotificationActionResolver();

    test('resolves direct route aliases to canonical internal route', () {
      final result = resolver.resolve('/home');

      expect(result, isNotNull);
      expect(result!.kind, NotificationActionKind.internal);
      expect(result.route, '/dashboard');
      expect(result.arguments, isNull);
    });

    test('resolves property detail with id argument', () {
      final result = resolver.resolve('/property-detail?id=prop-42');

      expect(result, isNotNull);
      expect(result!.kind, NotificationActionKind.internal);
      expect(result.route, '/property-detail');
      expect(result.arguments, 'prop-42');
    });

    test('resolves social editor with arguments map', () {
      final result = resolver.resolve('/social/editor?propertyId=property-9');

      expect(result, isNotNull);
      expect(result!.kind, NotificationActionKind.internal);
      expect(result.route, '/social/editor');
      expect(result.arguments, {'propertyId': 'property-9'});
    });

    test('resolves kayon custom scheme links', () {
      final result = resolver.resolve('kayon://property-detail?propertyId=abc');

      expect(result, isNotNull);
      expect(result!.kind, NotificationActionKind.internal);
      expect(result.route, '/property-detail');
      expect(result.arguments, 'abc');
    });

    test('resolves unknown http links as external', () {
      final result = resolver.resolve('https://example.org/anything?q=1');

      expect(result, isNotNull);
      expect(result!.kind, NotificationActionKind.external);
      expect(result.uri, isNotNull);
      expect(result.uri.toString(), 'https://example.org/anything?q=1');
    });

    test('returns null for unsupported scheme', () {
      final result = resolver.resolve('mailto:test@example.org');

      expect(result, isNull);
    });

    test('returns null when required dynamic parameter is missing', () {
      final result = resolver.resolve('/property-detail');

      expect(result, isNull);
    });
  });
}
