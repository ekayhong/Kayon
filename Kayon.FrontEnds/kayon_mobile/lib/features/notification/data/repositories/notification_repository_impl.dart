library;

import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../models/app_notification_model.dart';
import '../models/notification_page.dart';
import '../../domain/repositories/notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final Dio _dio;

  NotificationRepositoryImpl({required Dio dio}) : _dio = dio;

  @override
  Future<NotificationPage> getNotifications({
    int page = 1,
    int pageSize = 20,
    bool unreadOnly = false,
  }) async {
    final response = await _dio.get(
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
    final response = await _dio.get(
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
