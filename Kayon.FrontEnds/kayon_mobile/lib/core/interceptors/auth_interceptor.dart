/// Auth Interceptor
/// Automatically refreshes tokens on 401 responses
library;

import 'package:dio/dio.dart';
import '../services/token_service.dart';

class AuthInterceptor extends Interceptor {
  final Dio _dio;

  AuthInterceptor(this._dio);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Add access token to all requests
    final accessToken = await TokenService.getAccessToken();
    if (accessToken != null) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Handle 401 Unauthorized - token expired
    if (err.response?.statusCode == 401) {
      final newToken = await TokenService.refreshAccessToken();

      if (newToken != null) {
        // Retry original request with new token
        final options = err.requestOptions;
        options.headers['Authorization'] = 'Bearer $newToken';

        try {
          final response = await _dio.fetch(options);
          handler.resolve(response);
          return;
        } catch (e) {
          // Retry failed, continue with original error
        }
      }

      // Refresh failed - redirect to login
      await TokenService.expireSession();
      // Optionally: trigger logout in auth provider
    }

    handler.next(err);
  }
}
