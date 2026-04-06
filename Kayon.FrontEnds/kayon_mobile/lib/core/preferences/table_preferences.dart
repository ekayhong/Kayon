import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';
import '../services/dio_service.dart';

class TablePreferencesStorage {
  static const String _prefix = 'table_prefs_v1';
  static const String _payloadKey = 'payload';
  static const String _metaKey = '_meta';
  static const String _updatedAtUtcKey = 'updatedAtUtc';
  static bool _remoteEndpointUnavailable = false;

  static String _buildKey({
    required String scope,
    required String userId,
    String? agencyId,
  }) {
    final normalizedScope = scope.trim().toLowerCase();
    final normalizedUser = userId.trim().isEmpty ? 'anonymous' : userId.trim();
    final normalizedAgency = (agencyId == null || agencyId.trim().isEmpty)
        ? 'noagency'
        : agencyId.trim();
    return '$_prefix.$normalizedScope.$normalizedUser.$normalizedAgency';
  }

  static Future<Map<String, dynamic>?> load({
    required String scope,
    required String userId,
    String? agencyId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _buildKey(scope: scope, userId: userId, agencyId: agencyId);
    final raw = prefs.getString(key);

    Map<String, dynamic>? localPayload;
    if (raw != null && raw.isNotEmpty) {
      try {
        localPayload = _decodeLocalPayload(jsonDecode(raw));
      } catch (_) {
        // Ignore malformed payloads and fallback to defaults.
      }
    }

    final remote = await _loadRemote(scope: scope, agencyId: agencyId);
    if (remote?.payload != null) {
      await prefs.setString(
        key,
        jsonEncode(
          _encodeLocalEnvelope(
            payload: remote!.payload!,
            updatedAtUtc: remote.updatedAtUtc,
          ),
        ),
      );
      return remote.payload;
    }

    return localPayload;
  }

  static Future<void> save({
    required String scope,
    required String userId,
    String? agencyId,
    required Map<String, dynamic> payload,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _buildKey(scope: scope, userId: userId, agencyId: agencyId);
    final localEnvelope = _decodeLocalEnvelope(prefs.getString(key));
    await prefs.setString(
      key,
      jsonEncode(
        _encodeLocalEnvelope(
          payload: payload,
          updatedAtUtc: localEnvelope.updatedAtUtc,
        ),
      ),
    );

    final remoteResult = await _saveRemote(
      scope: scope,
      agencyId: agencyId,
      payload: payload,
      clientUpdatedAtUtc: localEnvelope.updatedAtUtc,
    );

    if (remoteResult.payload != null) {
      await prefs.setString(
        key,
        jsonEncode(
          _encodeLocalEnvelope(
            payload: remoteResult.payload!,
            updatedAtUtc: remoteResult.updatedAtUtc,
          ),
        ),
      );
    }
  }

  static Future<void> clear({
    required String scope,
    required String userId,
    String? agencyId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _buildKey(scope: scope, userId: userId, agencyId: agencyId);
    await prefs.remove(key);
    await _deleteRemote(scope: scope, agencyId: agencyId);
  }

  static Future<_RemoteResult?> _loadRemote({
    required String scope,
    String? agencyId,
  }) async {
    if (_remoteEndpointUnavailable) {
      return null;
    }

    try {
      final response = await DioService().client.get(
        '${ApiConstants.userTablePreferencesEndpoint}/$scope',
        queryParameters: _queryParams(agencyId),
      );

      return _parseRemoteResponse(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        _remoteEndpointUnavailable = true;
        return null;
      }
    } catch (_) {
      // Ignore remote sync failures and fallback to local storage.
    }

    return null;
  }

  static Future<_RemoteResult> _saveRemote({
    required String scope,
    String? agencyId,
    required Map<String, dynamic> payload,
    DateTime? clientUpdatedAtUtc,
  }) async {
    if (_remoteEndpointUnavailable) {
      return const _RemoteResult();
    }

    try {
      final response = await DioService().client.put(
        '${ApiConstants.userTablePreferencesEndpoint}/$scope',
        data: {
          'agencyId': agencyId,
          'clientUpdatedAtUtc': clientUpdatedAtUtc?.toUtc().toIso8601String(),
          'payload': payload,
        },
      );
      return _parseRemoteResponse(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 409 && e.response?.data != null) {
        final conflict = _parseRemoteResponse(e.response!.data);
        if (conflict.payload != null) {
          return conflict;
        }
      }
      if (e.response?.statusCode == 404) {
        _remoteEndpointUnavailable = true;
        return const _RemoteResult();
      }
    } catch (_) {
      // Keep local save as source of truth when network is unavailable.
    }

    return const _RemoteResult();
  }

  static Future<void> _deleteRemote({
    required String scope,
    String? agencyId,
  }) async {
    if (_remoteEndpointUnavailable) {
      return;
    }

    try {
      await DioService().client.delete(
        '${ApiConstants.userTablePreferencesEndpoint}/$scope',
        queryParameters: _queryParams(agencyId),
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        _remoteEndpointUnavailable = true;
        return;
      }
    } catch (_) {
      // Ignore remote delete failures and keep local clear completed.
    }
  }

  static Map<String, dynamic> _queryParams(String? agencyId) {
    if (agencyId == null || agencyId.trim().isEmpty) {
      return <String, dynamic>{};
    }

    return <String, dynamic>{'agencyId': agencyId};
  }

  static Map<String, dynamic>? _decodeLocalPayload(dynamic decoded) {
    if (decoded is! Map<String, dynamic>) {
      return null;
    }

    if (decoded[_payloadKey] is Map<String, dynamic>) {
      return decoded[_payloadKey] as Map<String, dynamic>;
    }

    // Backward compatibility with existing flat payload format.
    return decoded;
  }

  static _LocalEnvelope _decodeLocalEnvelope(String? raw) {
    if (raw == null || raw.isEmpty) {
      return const _LocalEnvelope();
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return const _LocalEnvelope();
      }

      if (decoded[_payloadKey] is Map<String, dynamic>) {
        final payload = decoded[_payloadKey] as Map<String, dynamic>;
        final meta = decoded[_metaKey];
        DateTime? updatedAtUtc;
        if (meta is Map<String, dynamic> && meta[_updatedAtUtcKey] is String) {
          updatedAtUtc = DateTime.tryParse(meta[_updatedAtUtcKey] as String);
        }
        return _LocalEnvelope(payload: payload, updatedAtUtc: updatedAtUtc);
      }

      return _LocalEnvelope(payload: decoded);
    } catch (_) {
      return const _LocalEnvelope();
    }
  }

  static Map<String, dynamic> _encodeLocalEnvelope({
    required Map<String, dynamic> payload,
    DateTime? updatedAtUtc,
  }) {
    return {
      _payloadKey: payload,
      _metaKey: {_updatedAtUtcKey: updatedAtUtc?.toUtc().toIso8601String()},
    };
  }

  static _RemoteResult _parseRemoteResponse(dynamic data) {
    if (data is! Map<String, dynamic>) {
      return const _RemoteResult();
    }

    final payload = data['payload'];
    final updatedAtValue = data['updatedAtUtc'];
    final updatedAtUtc = updatedAtValue is String
        ? DateTime.tryParse(updatedAtValue)
        : null;

    if (payload is Map<String, dynamic>) {
      return _RemoteResult(payload: payload, updatedAtUtc: updatedAtUtc);
    }

    return _RemoteResult(updatedAtUtc: updatedAtUtc);
  }
}

class _LocalEnvelope {
  final Map<String, dynamic>? payload;
  final DateTime? updatedAtUtc;

  const _LocalEnvelope({this.payload, this.updatedAtUtc});
}

class _RemoteResult {
  final Map<String, dynamic>? payload;
  final DateTime? updatedAtUtc;

  const _RemoteResult({this.payload, this.updatedAtUtc});
}
