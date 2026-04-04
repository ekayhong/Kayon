/// Auth Repository Interface and Implementation
library;

import '../../../user/data/models/user_model.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/services/token_service.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/services/error_handler.dart';
import '../../../../core/services/dio_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';

abstract class AuthRepository {
  Future<AuthResult> login(
    String email,
    String password, {
    String? altchaPayload,
  });

  Future<AuthResult> signup({
    required String civility,
    required String firstName,
    required String lastName,
    required String email,
    required String phoneNumber,
    required String password,
    String? address,
    String? altchaPayload,
  });

  Future<AuthResult> logout();
  Future<User?> getCurrentUser();
  Future<ForgotPasswordStartResult> startForgotPassword({
    required String email,
    required String recoveryCode,
    required String altchaPayload,
  });
  Future<GenericActionResult> resetForgotPassword({
    required String resetToken,
    required String newPassword,
  });
  Future<PasswordRecoverySetupResult> setupPasswordRecovery();
}

class AuthResult {
  final bool isSuccess;
  final User? user;
  final String? accessToken;
  final String? errorMessage;
  final Map<String, dynamic>? extra;

  AuthResult.success(this.user, this.accessToken, {this.extra})
    : isSuccess = true,
      errorMessage = null;

  AuthResult.failure(this.errorMessage, {this.extra})
    : isSuccess = false,
      user = null,
      accessToken = null;
}

class ForgotPasswordStartResult {
  final bool isSuccess;
  final String? resetToken;
  final DateTime? expiresAt;
  final String? errorMessage;

  ForgotPasswordStartResult.success(this.resetToken, this.expiresAt)
    : isSuccess = true,
      errorMessage = null;

  ForgotPasswordStartResult.failure(this.errorMessage)
    : isSuccess = false,
      resetToken = null,
      expiresAt = null;
}

class GenericActionResult {
  final bool isSuccess;
  final String? message;
  final String? errorMessage;

  GenericActionResult.success(this.message)
    : isSuccess = true,
      errorMessage = null;

  GenericActionResult.failure(this.errorMessage)
    : isSuccess = false,
      message = null;
}

class PasswordRecoverySetupResult {
  final bool isSuccess;
  final String? secret;
  final String? otpauthUri;
  final List<String>? recoveryCodes;
  final String? errorMessage;

  PasswordRecoverySetupResult.success({
    required this.secret,
    required this.otpauthUri,
    required this.recoveryCodes,
  }) : isSuccess = true,
       errorMessage = null;

  PasswordRecoverySetupResult.failure(this.errorMessage)
    : isSuccess = false,
      secret = null,
      otpauthUri = null,
      recoveryCodes = null;
}

class AuthRepositoryImpl implements AuthRepository {
  final DioService dioService;

  AuthRepositoryImpl({required this.dioService});

  @override
  Future<AuthResult> login(
    String email,
    String password, {
    String? altchaPayload,
  }) async {
    try {
      debugPrint('🔑 Login attempt for: $email');
      debugPrint('📦 AltchaPayload presente: ${altchaPayload != null}');
      if (altchaPayload != null) {
        debugPrint('📦 AltchaPayload length: ${altchaPayload.length}');
        debugPrint(
          '📦 AltchaPayload preview: ${altchaPayload.substring(0, altchaPayload.length > 100 ? 100 : altchaPayload.length)}...',
        );
      }

      final response = await dioService.client.post(
        ApiConstants.loginEndpoint,
        data: {
          'email': email,
          'password': password,
          'altchaPayload': altchaPayload,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final userData = data['data']?['user'];
        final accessToken = data['data']?['accessToken'];
        final refreshToken = data['data']?['refreshToken'];

        if (userData != null && accessToken != null && refreshToken != null) {
          final user = User.fromJson(userData);
          await SecureStorageService.saveUser(userData);
          await SecureStorageService.saveRememberMe(true);
          await TokenService.saveTokens(
            accessToken: accessToken,
            refreshToken: refreshToken,
          );
          return AuthResult.success(user, accessToken);
        }
      }

      final errorMessage = response.data['message'] ?? 'Login failed';
      return AuthResult.failure(errorMessage);
    } on DioException catch (e) {
      debugPrint('❌ DioException during login:');
      debugPrint('   Status code: ${e.response?.statusCode}');
      debugPrint('   Response data: ${e.response?.data}');
      debugPrint('   Message: ${e.message}');
      final error = ErrorHandler.handleError(e);
      return AuthResult.failure(error.message);
    } on FormatException catch (e) {
      return AuthResult.failure('Invalid response format: ${e.message}');
    } on TypeError catch (e) {
      return AuthResult.failure('Data type error: ${e.toString()}');
    } catch (e) {
      return AuthResult.failure('Unexpected login error: ${e.toString()}');
    }
  }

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
    try {
      debugPrint('[SIGNUP] Appel API ${ApiConstants.usersEndpoint}');
      debugPrint(
        '[SIGNUP] Payload: civility=$civility, firstName=$firstName, lastName=$lastName, email=$email, phoneNumber=$phoneNumber, password=***, address=$address',
      );
      final response = await dioService.client.post(
        ApiConstants.usersEndpoint,
        data: {
          'civility': civility,
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'phone': phoneNumber,
          'password': password,
          'address': address,
          ...?(altchaPayload == null ? null : {'altchaPayload': altchaPayload}),
        },
      );
      debugPrint('[SIGNUP] Status: \\${response.statusCode}');
      debugPrint('[SIGNUP] Response: \\${response.data}');

      if (response.statusCode == 201) {
        // Cas 1 : structure classique (data.user)
        final data = response.data['data'] ?? response.data;
        final userData = data['user'];
        final accessToken = data['accessToken'];
        final refreshToken = data['refreshToken'];
        if (userData != null) {
          final user = User.fromJson(userData);
          await SecureStorageService.saveUser(userData);
          if (accessToken != null && refreshToken != null) {
            await TokenService.saveTokens(
              accessToken: accessToken,
              refreshToken: refreshToken,
            );
          }
          return AuthResult.success(user, accessToken);
        }
      }

      if (response.statusCode == 200) {
        // Cas 2 : inscription en attente de confirmation email.
        // Format API attendu: { data: { message: string, emailSent: bool } }
        final data = response.data['data'] ?? response.data;
        final message = (data is Map<String, dynamic>)
            ? (data['message'] as String?)
            : null;
        final emailSent = (data is Map<String, dynamic>)
            ? (data['emailSent'] as bool?)
            : null;

        return AuthResult.success(
          null,
          null,
          extra: {
            ...?(message == null ? null : {'message': message}),
            'emailSent': emailSent ?? true,
          },
        );
      }

      final errorMessage = response.data['message'] ?? 'Signup failed';
      return AuthResult.failure(errorMessage);
    } catch (e) {
      if (e is DioException) {
        debugPrint(
          '[SIGNUP][ERROR] DioException: status=${e.response?.statusCode}',
        );
        debugPrint('[SIGNUP][ERROR] Response data: ${e.response?.data}');
      }
      final error = ErrorHandler.handleError(e);
      return AuthResult.failure(error.message);
    }
  }

  @override
  Future<AuthResult> logout() async {
    try {
      await TokenService.clearTokens();
      return AuthResult.success(null, null);
    } on Exception catch (e) {
      return AuthResult.failure('Logout error: ${e.toString()}');
    }
  }

  @override
  Future<User?> getCurrentUser() async {
    final remember = await SecureStorageService.getRememberMe();
    if (remember == false) {
      await SecureStorageService.clearAuthData();
      return null;
    }
    final userJson = await SecureStorageService.getUser();
    if (userJson != null) {
      return User.fromJson(jsonDecode(userJson));
    }
    return null;
  }

  @override
  Future<ForgotPasswordStartResult> startForgotPassword({
    required String email,
    required String recoveryCode,
    required String altchaPayload,
  }) async {
    try {
      final response = await dioService.client.post(
        '/auth/forgot-password/start',
        data: {
          'email': email,
          'recoveryCode': recoveryCode,
          'altchaPayload': altchaPayload,
        },
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'] as Map<String, dynamic>?;
        final resetToken = data?['resetToken'] as String?;
        final expiresAtRaw = data?['expiresAt'] as String?;

        if (resetToken != null && expiresAtRaw != null) {
          return ForgotPasswordStartResult.success(
            resetToken,
            DateTime.tryParse(expiresAtRaw),
          );
        }
      }

      final errorMessage = response.data['message'] ?? 'Échec de vérification';
      return ForgotPasswordStartResult.failure(errorMessage);
    } catch (e) {
      final error = ErrorHandler.handleError(e);
      return ForgotPasswordStartResult.failure(error.message);
    }
  }

  @override
  Future<GenericActionResult> resetForgotPassword({
    required String resetToken,
    required String newPassword,
  }) async {
    try {
      final response = await dioService.client.post(
        '/auth/forgot-password/reset',
        data: {'resetToken': resetToken, 'newPassword': newPassword},
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final message = response.data['message'] as String?;
        return GenericActionResult.success(
          message ?? 'Mot de passe réinitialisé avec succès',
        );
      }

      final errorMessage =
          response.data['message'] ?? 'Échec de réinitialisation';
      return GenericActionResult.failure(errorMessage);
    } catch (e) {
      final error = ErrorHandler.handleError(e);
      return GenericActionResult.failure(error.message);
    }
  }

  @override
  Future<PasswordRecoverySetupResult> setupPasswordRecovery() async {
    try {
      final response = await dioService.client.post('/auth/recovery/setup');

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'] as Map<String, dynamic>?;
        final secret = data?['secret'] as String?;
        final otpauthUri = data?['otpauthUri'] as String?;
        final recoveryCodes = (data?['recoveryCodes'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList();

        if (secret != null && otpauthUri != null && recoveryCodes != null) {
          return PasswordRecoverySetupResult.success(
            secret: secret,
            otpauthUri: otpauthUri,
            recoveryCodes: recoveryCodes,
          );
        }
      }

      final errorMessage =
          response.data['message'] ??
          'Impossible de configurer la récupération';
      return PasswordRecoverySetupResult.failure(errorMessage);
    } catch (e) {
      final error = ErrorHandler.handleError(e);
      return PasswordRecoverySetupResult.failure(error.message);
    }
  }
}
