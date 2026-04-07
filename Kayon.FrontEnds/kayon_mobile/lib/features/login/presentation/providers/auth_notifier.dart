import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import '../../../user/data/models/user_model.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/services/firebase_messaging_service.dart';
import '../../../notification/presentation/notifiers/notification_notifier.dart';
import '../../data/models/auth_state.dart';
import '../../domain/usecases/auth_usecases.dart';
import '../../data/repositories/auth_repository_provider.dart';
import '../../data/repositories/auth_repository.dart';

class AuthNotifier extends Notifier<AuthState> {
  late AuthRepository _repository;
  late LoginUseCase _loginUseCase;
  late LogoutUseCase _logoutUseCase;

  @override
  AuthState build() {
    _repository = ref.watch(authRepositoryProvider);
    _loginUseCase = LoginUseCase(_repository);
    _logoutUseCase = LogoutUseCase(_repository);
    _checkAuthStatus();
    return const AuthState.initial();
  }

  Future<void> _checkAuthStatus() async {
    final user = await _repository.getCurrentUser();
    if (user != null) {
      state = AuthState.authenticated(user);

      // Connect to real-time notifications for already authenticated users
      try {
        final notificationNotifier = GetIt.instance<NotificationNotifier>();
        await notificationNotifier.connectRealtime();
        await FirebaseMessagingService.instance
            .registerCurrentTokenIfAuthenticated();
      } catch (e) {
        // Non-critical: real-time notifications connection failed
        debugPrint('Warning: Failed to connect to real-time notifications: $e');
      }
    } else {
      state = const AuthState.unauthenticated();
    }
  }

  Future<void> login(
    String email,
    String password, {
    String? altchaPayload,
  }) async {
    state = const AuthState.loading();
    final result = await _loginUseCase(
      email,
      password,
      altchaPayload: altchaPayload,
    );
    if (result.isSuccess && result.user != null) {
      state = AuthState.authenticated(result.user!);

      // Connect to real-time notifications after successful login
      try {
        final notificationNotifier = GetIt.instance<NotificationNotifier>();
        await notificationNotifier.connectRealtime();
        await FirebaseMessagingService.instance
            .registerCurrentTokenIfAuthenticated();
      } catch (e) {
        // Non-critical: real-time notifications connection failed
        debugPrint(
          'Warning: Failed to connect to real-time notifications after login: $e',
        );
      }
    } else {
      state = AuthState.error(result.errorMessage ?? 'Erreur de connexion');
    }
  }

  Future<void> logout() async {
    state = const AuthState.loading();
    await _logoutUseCase();
    state = const AuthState.unauthenticated();
  }

  Future<void> syncCurrentUser(User user) async {
    await SecureStorageService.saveUser(user.toJson());
    state = AuthState.authenticated(user);
  }

  User? get currentUser =>
      state.maybeWhen(authenticated: (user) => user, orElse: () => null);
}

final authNotifierProvider = NotifierProvider<AuthNotifier, AuthState>(() {
  return AuthNotifier();
});
