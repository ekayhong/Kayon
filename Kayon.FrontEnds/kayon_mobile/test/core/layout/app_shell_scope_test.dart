import 'package:flutter_test/flutter_test.dart';
import 'package:kayon_mobile/core/layout/app_shell_scope.dart';

void main() {
  group('AppShellController navigation binding', () {
    test('navigateToIndex returns false when no handler is bound', () {
      final controller = AppShellController();

      final didNavigate = controller.navigateToIndex(1);

      expect(didNavigate, isFalse);
    });

    test('navigateToIndex forwards index when handler is bound', () {
      final controller = AppShellController();
      int? capturedIndex;

      controller.bindNavigateToIndex((index) {
        capturedIndex = index;
      });

      final didNavigate = controller.navigateToIndex(3);

      expect(didNavigate, isTrue);
      expect(capturedIndex, 3);
    });

    test('navigateToIndex returns false after handler is cleared', () {
      final controller = AppShellController();
      controller.bindNavigateToIndex((_) {});
      controller.clearNavigateToIndexHandler();

      final didNavigate = controller.navigateToIndex(2);

      expect(didNavigate, isFalse);
    });
  });
}
