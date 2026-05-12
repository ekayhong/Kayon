import '../services/secure_storage_service.dart';
import '../constants/api_constants.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';

class TokenService {
  static final ValueNotifier<bool> authState = ValueNotifier<bool>(false);
  static final ValueNotifier<String?> sessionMessage = ValueNotifier<String?>(
    null,
  );

  static Future<void> syncAuthStateFromStorage() async {
    authState.value = await hasValidTokens();
  }

  // Save both tokens
  static Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      SecureStorageService.saveToken(accessToken),
      SecureStorageService.saveRefreshToken(refreshToken),
    ]);
    authState.value = true;
  }

  static Future<void> expireSession([String? message]) async {
    sessionMessage.value =
        message ?? 'Session expirée, veuillez vous reconnecter.';
    await clearTokens();
  }

  // Get access token
  static Future<String?> getAccessToken() async {
    return await SecureStorageService.getToken();
  }

  // Get refresh token
  static Future<String?> getRefreshToken() async {
    return await SecureStorageService.getRefreshToken();
  }

  // Refresh access token automatically
  static Future<String?> refreshAccessToken() async {
    try {
      final refreshToken = await getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        debugPrint('No refresh token available');
        await expireSession('Session expirée (refresh token absent).');
        return null;
      }

      // Use a raw Dio client for refresh to avoid interceptor recursion.
      final response = await Dio(
        BaseOptions(
          baseUrl: ApiConstants.baseUrl,
          connectTimeout: ApiConstants.timeout,
          receiveTimeout: ApiConstants.timeout,
          headers: ApiConstants.defaultHeaders,
        ),
      ).post('/auth/refresh', data: {'refreshToken': refreshToken});

      if (response.statusCode == 200) {
        final data = response.data['data'];
        final newAccessToken = data['accessToken'];
        final newRefreshToken = data['refreshToken'];

        if (newAccessToken != null && newRefreshToken != null) {
          await saveTokens(
            accessToken: newAccessToken,
            refreshToken: newRefreshToken,
          );
          return newAccessToken;
        }
      }

      debugPrint('Refresh token failed with status: ${response.statusCode}');
      await expireSession();
      return null;
    } catch (e) {
      debugPrint('Error refreshing token: $e');
      await expireSession();
      return null;
    }
  }

  // Clear all tokens
  static Future<void> clearTokens() async {
    await SecureStorageService.clearAuthData();
    authState.value = false;
  }

  static Future<String?> ensureFreshAccessToken({
    Duration minValidity = const Duration(minutes: 2),
  }) async {
    final accessToken = await getAccessToken();
    if (accessToken == null || accessToken.isEmpty) {
      return null;
    }

    final expiryDate = _extractExpiry(accessToken);
    if (expiryDate == null) {
      // If we can't decode expiry, keep current token and let API validate.
      return accessToken;
    }

    final now = DateTime.now();
    final refreshThreshold = now.add(minValidity);
    if (expiryDate.isAfter(refreshThreshold)) {
      return accessToken;
    }

    return await refreshAccessToken();
  }

  // Check if tokens exist and are not expired (with 5min buffer)
  static Future<bool> hasValidTokens() async {
    try {
      final accessToken = await getAccessToken();
      final refreshToken = await getRefreshToken();

      if (accessToken == null || refreshToken == null) {
        return false;
      }

      final expiryDate = _extractExpiry(accessToken);
      if (expiryDate == null) return true;
      final now = DateTime.now();

      // Add 5min buffer: if token expires in <5min, try refresh
      final bufferTime = now.add(const Duration(minutes: 5));

      if (expiryDate.isBefore(bufferTime)) {
        // Token expires soon, try to refresh
        final newToken = await refreshAccessToken();
        return newToken != null;
      }

      return true;
    } catch (e) {
      debugPrint('Error checking token validity: $e');
      return false;
    }
  }

  static DateTime? _extractExpiry(String jwt) {
    try {
      final parts = jwt.split('.');
      if (parts.length != 3) return null;

      final payload = parts[1];
      final normalized = base64Url.normalize(payload);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final Map<String, dynamic> json = jsonDecode(decoded);

      final exp = json['exp'];
      if (exp is! num) return null;
      return DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000);
    } catch (_) {
      return null;
    }
  }
}
