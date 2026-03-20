/// Secure Storage Service
/// Handles secure storage operations for sensitive data
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class SecureStorageService {
  static const _storage = FlutterSecureStorage();

  static bool get _useWebStorage => kIsWeb;

  static Future<void> _writeValue(String key, String value) async {
    if (_useWebStorage) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
      return;
    }
    await _storage.write(key: key, value: value);
  }

  static Future<String?> _readValue(String key) async {
    if (_useWebStorage) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(key);
    }
    return await _storage.read(key: key);
  }

  static Future<void> _deleteValue(String key) async {
    if (_useWebStorage) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(key);
      return;
    }
    await _storage.delete(key: key);
  }

  static Future<void> _deleteAll() async {
    if (_useWebStorage) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      return;
    }
    await _storage.deleteAll();
  }

  // Keys for secure storage
  static const String _userKey = 'current_user';
  static const String _tokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _lastEmailKey = 'last_login_email';
  static const String _recentEmailsKey = 'recent_login_emails';
  static const String _rememberMeKey = 'remember_me';

  // User data
  static Future<void> saveUser(Map<String, dynamic> userData) async {
    final jsonString = jsonEncode(userData);
    await _writeValue(_userKey, jsonString);
  }

  static Future<String?> getUser() async {
    return await _readValue(_userKey);
  }

  static Future<void> deleteUser() async {
    await _deleteValue(_userKey);
  }

  // Token management
  static Future<void> saveToken(String token) async {
    await _writeValue(_tokenKey, token);
  }

  static Future<String?> getToken() async {
    return await _readValue(_tokenKey);
  }

  static Future<void> saveRefreshToken(String refreshToken) async {
    await _writeValue(_refreshTokenKey, refreshToken);
  }

  static Future<String?> getRefreshToken() async {
    return await _readValue(_refreshTokenKey);
  }

  static Future<void> clearAuthData() async {
    await Future.wait([
      _deleteValue(_userKey),
      _deleteValue(_tokenKey),
      _deleteValue(_refreshTokenKey),
    ]);
  }

  // Last login email
  static Future<void> saveLastEmail(String email) async {
    await _writeValue(_lastEmailKey, email);
  }

  static Future<String?> getLastEmail() async {
    return await _readValue(_lastEmailKey);
  }

  static Future<void> clearLastEmail() async {
    await _deleteValue(_lastEmailKey);
  }

  static Future<void> addRecentEmail(String email, {int max = 5}) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty) return;
    final current = await getRecentEmails();
    final updated = [trimmed, ...current.where((e) => e != trimmed)];
    if (updated.length > max) {
      updated.removeRange(max, updated.length);
    }
    await _writeValue(_recentEmailsKey, jsonEncode(updated));
  }

  static Future<List<String>> getRecentEmails() async {
    final raw = await _readValue(_recentEmailsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded.whereType<String>().where((e) => e.isNotEmpty).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> clearRecentEmails() async {
    await _deleteValue(_recentEmailsKey);
  }

  // Remember me preference
  static Future<void> saveRememberMe(bool remember) async {
    await _writeValue(_rememberMeKey, remember ? 'true' : 'false');
  }

  static Future<bool?> getRememberMe() async {
    final raw = await _readValue(_rememberMeKey);
    if (raw == null) return null;
    return raw == 'true';
  }

  // Clear all secure data
  static Future<void> clearAll() async {
    await _deleteAll();
  }
}
