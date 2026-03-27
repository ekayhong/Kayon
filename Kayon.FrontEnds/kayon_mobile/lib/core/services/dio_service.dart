import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import 'dart:async';
import '../constants/api_constants.dart';
import 'token_service.dart';
import '../../app/app.dart';
import '../../features/login/presentation/screens/login_screen.dart';

/// Exceptions personnalisées pour API
class ApiException implements Exception {
  final String message;
  final String? code;
  final int? statusCode;
  final dynamic originalError;

  ApiException({
    required this.message,
    this.code,
    this.statusCode,
    this.originalError,
  });

  @override
  String toString() =>
      'ApiException: $message (code: $code, status: $statusCode)';
}

class ValidationException extends ApiException {
  ValidationException({required super.message})
    : super(code: 'VALIDATION_ERROR');
}

class AuthenticationException extends ApiException {
  AuthenticationException({required super.message}) : super(code: 'AUTH_ERROR');
}

class NetworkException extends ApiException {
  NetworkException({required super.message}) : super(code: 'NETWORK_ERROR');
}

/// Service Dio avec validation robuste
class DioService {
  static final DioService _instance = DioService._internal();
  factory DioService() => _instance;

  late final Dio _dio;
  late final Dio _documentsClient;
  late final Dio _socialClient;
  late final Logger _logger;
  Dio? _customDio;
  Completer<String?>? _refreshCompleter;

  DioService._internal() {
    _logger = Logger();
    _dio = _createDefaultDio();
    _documentsClient = _createDocumentsClient();
    _socialClient = _createSocialClient();
  }

  /// Permet d'injecter un Dio personnalisé (ex: pour les tests)
  void setCustomDio(Dio dio) {
    _customDio = dio;
  }

  /// Utilise le Dio personnalisé si défini, sinon le Dio par défaut
  Dio get client => _customDio ?? _dio;

  /// Client Dio spécifique pour l'API Documents
  Dio get documentsClient => _documentsClient;

  /// Client Dio spécifique pour l'API Social
  Dio get socialClient => _socialClient;

  Dio _createDefaultDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.timeout,
        receiveTimeout: ApiConstants.timeout,
        headers: ApiConstants.defaultHeaders,
        validateStatus: (status) {
          // Lever une exception pour 401 et 5xx
          return status != null && status < 400;
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // ✅ Validation de l'URL
          _validateRequestPath(options.path);

          // ✅ Ajout du token si disponible
          final token = await TokenService.ensureFreshAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
            final previewLength = token.length < 20 ? token.length : 20;
            final tokenPreview = token.substring(0, previewLength);
            _logger.d('🔑 Token added to request: $tokenPreview...');
          } else {
            _logger.w('⚠️ No token available for request');

            // Ne jamais envoyer une requête protégée sans token.
            if (!_isAuthPath(options.path)) {
              await TokenService.expireSession(
                'Session expirée, veuillez vous reconnecter.',
              );
              _redirectToLogin();
              return handler.reject(
                DioException(
                  requestOptions: options,
                  type: DioExceptionType.badResponse,
                  response: Response(
                    requestOptions: options,
                    statusCode: 401,
                    data: {'message': 'No refresh token available'},
                  ),
                  error: 'No token available for protected request',
                ),
              );
            }
          }

          _logger.d('📤 Request: ${options.method} ${options.path}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          try {
            final status = response.statusCode;
            final path = response.requestOptions.path;
            _logger.d('📥 Response: $status $path');
          } catch (_) {
            // Never break request flow because of diagnostics logging.
          }
          return handler.next(response);
        },
        onError: (DioException e, handler) async {
          _logger.e(
            '❌ Error: ${e.message}',
            error: e,
            stackTrace: e.stackTrace,
          );

          // ✅ Gestion des erreurs 401 avec refresh
          if (e.response?.statusCode == 401) {
            final path = e.requestOptions.path;
            _logger.e('❌ 401 Error on path: $path');

            // Si c'est déjà une requête de refresh ou login, ne pas retry
            if (_isAuthPath(path) || path.contains('refresh')) {
              _logger.e('❌ Auth/refresh path failed, redirecting to login');
              await TokenService.expireSession();
              _redirectToLogin();
              return handler.reject(e);
            }

            try {
              final newToken = await _getOrRefreshToken();
              if (newToken == null) {
                _logger.e('❌ Token refresh failed, redirecting to login');
                await TokenService.expireSession();
                _redirectToLogin();
                return handler.reject(e);
              }

              final requestOptions = e.requestOptions;
              requestOptions.headers['Authorization'] = 'Bearer $newToken';
              final response = await dio.fetch(requestOptions);
              return handler.resolve(response);
            } catch (err) {
              _logger.e('Token refresh failed', error: err);
              await TokenService.expireSession();
              _redirectToLogin();
              return handler.reject(e);
            }
          }

          return handler.next(e);
        },
      ),
    );

    return dio;
  }

  /// ✅ Crée un client Dio pour l'API Documents avec authentification
  Dio _createDocumentsClient() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.documentsBaseUrl,
        connectTimeout: ApiConstants.timeout,
        receiveTimeout: ApiConstants.timeout,
        headers: ApiConstants.defaultHeaders,
        validateStatus: (status) {
          return status != null && status < 400;
        },
      ),
    );

    // Ajoute le même intercepteur d'authentification
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          _validateRequestPath(options.path);

          // Ajout du token si disponible
          final token = await TokenService.ensureFreshAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
            _logger.d('🔑 [Documents API] Token added to request');
          } else {
            _logger.w('⚠️ [Documents API] No token available for request');

            if (!_isAuthPath(options.path)) {
              await TokenService.expireSession(
                'Session expirée, veuillez vous reconnecter.',
              );
              _redirectToLogin();
              return handler.reject(
                DioException(
                  requestOptions: options,
                  type: DioExceptionType.badResponse,
                  response: Response(
                    requestOptions: options,
                    statusCode: 401,
                    data: {'message': 'No refresh token available'},
                  ),
                  error: 'No token available for protected request',
                ),
              );
            }
          }

          _logger.d(
            '📤 [Documents API] Request: ${options.method} ${options.path}',
          );
          return handler.next(options);
        },
        onResponse: (response, handler) {
          try {
            final status = response.statusCode;
            final path = response.requestOptions.path;
            _logger.d('📥 [Documents API] Response: $status $path');
          } catch (_) {
            // Never break request flow because of diagnostics logging.
          }
          return handler.next(response);
        },
        onError: (DioException e, handler) async {
          _logger.e('❌ [Documents API] Error: ${e.message}');

          if (e.response?.statusCode == 401) {
            final path = e.requestOptions.path;
            if (_isAuthPath(path) || path.contains('refresh')) {
              await TokenService.expireSession();
              _redirectToLogin();
              return handler.reject(e);
            }

            final newToken = await _getOrRefreshToken();
            if (newToken == null) {
              await TokenService.expireSession();
              _redirectToLogin();
              return handler.reject(e);
            }

            final requestOptions = e.requestOptions;
            requestOptions.headers['Authorization'] = 'Bearer $newToken';
            final retryResponse = await dio.fetch(requestOptions);
            return handler.resolve(retryResponse);
          }

          return handler.next(e);
        },
      ),
    );

    return dio;
  }

  /// ✅ Crée un client Dio pour l'API Social avec authentification
  Dio _createSocialClient() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.socialBaseUrl,
        connectTimeout: ApiConstants.timeout,
        receiveTimeout: ApiConstants.timeout,
        headers: ApiConstants.defaultHeaders,
        validateStatus: (status) => status != null && status < 400,
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          _logger.d('📤 [Social API] ${options.method} ${options.uri}');
          final token = await TokenService.ensureFreshAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
            _logger.d('🔑 [Social API] Token added to request');
          } else {
            _logger.w('⚠️ [Social API] No token available');
            await TokenService.expireSession('Session expirée.');
            _redirectToLogin();
            return handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.badResponse,
                response: Response(
                  requestOptions: options,
                  statusCode: 401,
                  data: {'message': 'No token'},
                ),
              ),
            );
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) async {
          if (e.response?.statusCode == 401) {
            final newToken = await _getOrRefreshToken();
            if (newToken == null) {
              await TokenService.expireSession();
              _redirectToLogin();
              return handler.reject(e);
            }
            e.requestOptions.headers['Authorization'] = 'Bearer $newToken';
            final retryResponse = await dio.fetch(e.requestOptions);
            return handler.resolve(retryResponse);
          }
          return handler.next(e);
        },
      ),
    );

    return dio;
  }

  /// ✅ Validation du chemin de requête
  void _validateRequestPath(String path) {
    if (path.isEmpty) {
      throw ValidationException(message: 'Request path cannot be empty');
    }
    if (path.contains('..')) {
      throw ValidationException(message: 'Invalid path traversal detected');
    }
  }

  bool _isAuthPath(String path) {
    final normalized = path.startsWith('/') ? path : '/$path';
    return normalized == ApiConstants.loginEndpoint ||
        normalized == ApiConstants.registerEndpoint ||
        normalized == ApiConstants.refreshTokenEndpoint ||
        normalized ==
            ApiConstants.usersEndpoint; // Autorise POST /users sans token
  }

  Future<String?> _getOrRefreshToken() async {
    if (_refreshCompleter != null) {
      _logger.d('⏳ Waiting ongoing token refresh');
      return _refreshCompleter!.future;
    }

    _refreshCompleter = Completer<String?>();
    try {
      final refreshed = await TokenService.refreshAccessToken();
      _refreshCompleter!.complete(refreshed);
      return refreshed;
    } catch (e) {
      _refreshCompleter!.completeError(e);
      rethrow;
    } finally {
      _refreshCompleter = null;
    }
  }

  void _redirectToLogin() {
    _logger.w('🔀 Redirecting to login screen...');
    final navigator = navigatorKey.currentState;
    if (navigator == null) {
      _logger.e('❌ Navigator state is null, cannot redirect');
      return;
    }

    _logger.i('✅ Navigating to login screen');
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  /// ✅ Validation de la réponse
  Map<String, dynamic> _validateResponse(Response response) {
    // Vérification du status code
    if (response.statusCode == null) {
      throw ValidationException(message: 'Response status code is null');
    }

    if (response.statusCode! >= 400) {
      final errorMessage = _extractErrorMessage(response);
      if (response.statusCode == 401) {
        Future.microtask(() {
          TokenService.expireSession();
          _redirectToLogin();
        });
        throw AuthenticationException(message: errorMessage);
      } else if (response.statusCode! >= 500) {
        throw ApiException(
          message: 'Server error: $errorMessage',
          statusCode: response.statusCode,
          code: 'SERVER_ERROR',
        );
      } else {
        throw ApiException(
          message: errorMessage,
          statusCode: response.statusCode,
          code: 'HTTP_ERROR',
        );
      }
    }

    // Vérification que data n'est pas null
    if (response.data == null) {
      throw ValidationException(message: 'Response data is null');
    }

    // Conversion en Map si c'est une String
    if (response.data is String) {
      throw ValidationException(
        message: 'Response data is string, expected JSON',
      );
    }

    // Vérification que c'est un Map
    if (response.data is! Map) {
      throw ValidationException(
        message: 'Response data is not a Map, got ${response.data.runtimeType}',
      );
    }

    return response.data as Map<String, dynamic>;
  }

  /// ✅ Extraction du message d'erreur
  String _extractErrorMessage(Response response) {
    try {
      if (response.data is Map) {
        final data = response.data as Map;
        return data['message'] as String? ??
            data['error'] as String? ??
            data['errors'] as String? ??
            'Unknown error';
      }
    } catch (e) {
      _logger.w('Failed to extract error message', error: e);
    }
    return 'HTTP ${response.statusCode}';
  }

  /// ✅ Effacement sécurisé des tokens
  Future<void> clearTokens() async {
    try {
      await TokenService.clearTokens();
      _logger.d('✅ Tokens cleared');
    } catch (e) {
      _logger.e('Failed to clear tokens', error: e);
      rethrow;
    }
  }

  /// ✅ GET avec validation
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      _validateRequestPath(path);
      if (queryParameters != null) {
        _validateQueryParameters(queryParameters);
      }

      final response = await client.get(
        path,
        queryParameters: queryParameters,
        options: options,
      );

      return _validateResponse(response);
    } on DioException catch (e) {
      throw NetworkException(message: 'GET request failed: ${e.message}');
    }
  }

  /// ✅ POST avec validation
  Future<Map<String, dynamic>> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      _validateRequestPath(path);
      if (queryParameters != null) {
        _validateQueryParameters(queryParameters);
      }
      if (data != null) {
        _validateRequestData(data);
      }

      final response = await client.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );

      return _validateResponse(response);
    } on DioException catch (e) {
      throw NetworkException(message: 'POST request failed: ${e.message}');
    }
  }

  /// ✅ PUT avec validation
  Future<Map<String, dynamic>> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      _validateRequestPath(path);
      if (queryParameters != null) {
        _validateQueryParameters(queryParameters);
      }
      if (data != null) {
        _validateRequestData(data);
      }

      final response = await client.put(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );

      return _validateResponse(response);
    } on DioException catch (e) {
      throw NetworkException(message: 'PUT request failed: ${e.message}');
    }
  }

  /// ✅ DELETE avec validation
  Future<Map<String, dynamic>> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      _validateRequestPath(path);
      if (queryParameters != null) {
        _validateQueryParameters(queryParameters);
      }
      if (data != null) {
        _validateRequestData(data);
      }

      final response = await client.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );

      return _validateResponse(response);
    } on DioException catch (e) {
      throw NetworkException(message: 'DELETE request failed: ${e.message}');
    }
  }

  /// ✅ Validation des paramètres de query
  void _validateQueryParameters(Map<String, dynamic> params) {
    for (final key in params.keys) {
      if (key.isEmpty) {
        throw ValidationException(
          message: 'Query parameter key cannot be empty',
        );
      }
      final value = params[key];
      if (value == null) {
        throw ValidationException(
          message: 'Query parameter "$key" cannot be null',
        );
      }
    }
  }

  /// ✅ Validation des données de requête
  void _validateRequestData(dynamic data) {
    if (data is Map) {
      for (final key in data.keys) {
        if (key is! String || key.isEmpty) {
          throw ValidationException(
            message: 'Request data keys must be non-empty strings',
          );
        }
      }
    } else if (data is! String && data is! List) {
      throw ValidationException(
        message:
            'Request data must be a Map, String, or List, got ${data.runtimeType}',
      );
    }
  }
}
