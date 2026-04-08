// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:kayon_mobile/app/app.dart';
import 'package:kayon_mobile/features/login/data/models/auth_state.dart';
import 'package:kayon_mobile/features/login/data/repositories/auth_repository.dart';
import 'package:kayon_mobile/features/login/data/repositories/auth_repository_provider.dart';
import 'package:kayon_mobile/features/user/data/models/user_model.dart';

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<AuthResult> login(
    String email,
    String password, {
    String? altchaPayload,
  }) async {
    return AuthResult.failure('Not used in this test');
  }

  @override
  Future<AuthResult> logout() async {
    return AuthResult.failure('Not used in this test');
  }

  @override
  Future<User?> getCurrentUser() async => null;

  @override
  Future<AuthResult> signup({
    required String civility,
    required String firstName,
    required String lastName,
    required String email,
    required String phoneNumber,
    required String password,
    String? address,
    String? altchaPayload,
  }) async {
    return AuthResult.failure('Not used in this test');
  }

  @override
  Future<ForgotPasswordStartResult> startForgotPassword({
    required String email,
    required String recoveryCode,
    required String altchaPayload,
  }) async {
    return ForgotPasswordStartResult.failure('Not used in this test');
  }

  @override
  Future<GenericActionResult> resetForgotPassword({
    required String resetToken,
    required String newPassword,
  }) async {
    return GenericActionResult.failure('Not used in this test');
  }

  @override
  Future<PasswordRecoverySetupResult> setupPasswordRecovery() async {
    return PasswordRecoverySetupResult.failure('Not used in this test');
  }
}

void main() {
  testWidgets('App loads splash then login screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
        ],
        child: const KayonApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Initialisation…'), findsOneWidget);
    expect(find.text('Kayon'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });
}
