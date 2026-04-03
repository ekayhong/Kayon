library;

import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../models/app_notification_model.dart';
import '../models/notification_page.dart';
import '../../domain/repositories/notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final Dio _dio;

  NotificationRepositoryImpl({required Dio dio}) : _dio = dio;

  bool _isTimeout(DioException e) {
    return e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout;
  }

  Future<Response<dynamic>> _getWithRetry(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final options = Options(
      connectTimeout: ApiConstants.notificationsConnectTimeout,
      receiveTimeout: ApiConstants.notificationsReceiveTimeout,
    );
    const retryDelays = <Duration>[
      Duration(seconds: 1),
      Duration(seconds: 2),
      Duration(seconds: 4),
    ];

    DioException? lastTimeoutError;

    for (var attempt = 0; attempt <= retryDelays.length; attempt++) {
      try {
        return await _dio.get(
          path,
          queryParameters: queryParameters,
          options: options,
        );
      } on DioException catch (e) {
        if (!_isTimeout(e)) rethrow;
        lastTimeoutError = e;

        if (attempt == retryDelays.length) {
          break;
        }

        await Future<void>.delayed(retryDelays[attempt]);
      }
    }

    throw lastTimeoutError ??
        DioException(
          requestOptions: RequestOptions(path: path),
          type: DioExceptionType.unknown,
          error: 'Unknown notification timeout error',
        );
  }

  @override
  Future<NotificationPage> getNotifications({
    int page = 1,
    int pageSize = 20,
    bool unreadOnly = false,
  }) async {
    final response = await _getWithRetry(
      ApiConstants.notificationsEndpoint,
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
        'unreadOnly': unreadOnly,
      },
    );

    final data = response.data as Map<String, dynamic>;
    final itemsRaw = (data['items'] ?? data['Items'] ?? []) as List<dynamic>;
    final items = itemsRaw
        .whereType<Map<String, dynamic>>()
        .map(AppNotification.fromJson)
        .toList();

    final totalCountRaw =
        data['totalCount'] ?? data['TotalCount'] ?? items.length;
    final pageRaw = data['page'] ?? data['Page'] ?? page;
    final pageSizeRaw = data['pageSize'] ?? data['PageSize'] ?? pageSize;

    return NotificationPage(
      items: items,
      totalCount: (totalCountRaw as num).toInt(),
      page: (pageRaw as num).toInt(),
      pageSize: (pageSizeRaw as num).toInt(),
    );
  }

  @override
  Future<int> getUnreadCount() async {
    final response = await _getWithRetry(
      ApiConstants.notificationsUnreadCountEndpoint,
    );
    final data = response.data as Map<String, dynamic>;
    final raw = data['count'] ?? data['Count'] ?? 0;
    return (raw as num).toInt();
  }

  @override
  Future<void> markAsRead(String id) async {
    await _dio.post('${ApiConstants.notificationsEndpoint}/$id/read');
  }

  @override
  Future<void> markAllAsRead() async {
    await _dio.post('${ApiConstants.notificationsEndpoint}/read-all');
  }

  @override
  Future<void> registerDeviceToken({
    required String token,
    required String platform,
  }) async {
    await _dio.post(
      ApiConstants.notificationsDevicesEndpoint,
      data: {'token': token, 'platform': platform},
    );
  }

  @override
  Future<void> unregisterDeviceToken(String token) async {
    await _dio.delete(
      ApiConstants.notificationsDevicesEndpoint,
      queryParameters: {'token': token},
    );
  }
}
