import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/dashboard_stats_model.dart';
import '../models/dashboard_snapshot_model.dart';

class DashboardRemoteDatasource {
  final Dio dio;

  DashboardRemoteDatasource(this.dio);

  Future<DashboardStatsModel> getDashboardStats({String? agencyId}) async {
    final queryParams = <String, dynamic>{};
    if (agencyId != null && agencyId.isNotEmpty) {
      queryParams['agencyId'] = agencyId;
      if (kDebugMode) {
        debugPrint(
          'DashboardRemoteDatasource: requesting stats for agencyId=$agencyId',
        );
      }
    } else {
      if (kDebugMode) {
        debugPrint('DashboardRemoteDatasource: requesting global stats');
      }
    }

    final response = await dio.get(
      '/dashboard/stats',
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );

    if (kDebugMode) {
      debugPrint(
        'DashboardRemoteDatasource: stats response status=${response.statusCode}',
      );
    }
    return DashboardStatsModel.fromJson(response.data);
  }

  Future<DashboardSnapshotModel> getSnapshot() async {
    final response = await dio.get('/dashboard/snapshot');
    return DashboardSnapshotModel.fromData(
      totalProperties: response.data['totalProperties'] ?? 0,
      totalContacts: response.data['totalContacts'] ?? 0,
      availableProperties: response.data['availableProperties'] ?? 0,
      soldProperties: response.data['soldProperties'] ?? 0,
      rentedProperties: response.data['rentedProperties'] ?? 0,
      recentProperties: [],
      recentContacts: [],
      generatedAt: DateTime.now(),
    );
  }

  Future<List<OpportunityMatchModel>> getOpportunities({int limit = 10}) async {
    final response = await dio.get(
      '/dashboard/opportunities',
      queryParameters: {'limit': limit},
    );
    return (response.data as List)
        .map((e) => OpportunityMatchModel.fromJson(e))
        .toList();
  }

  Future<List<DashboardAlertModel>> getAlerts({int limit = 20}) async {
    final response = await dio.get(
      '/dashboard/alerts',
      queryParameters: {'limit': limit},
    );
    return (response.data as List)
        .map((e) => DashboardAlertModel.fromJson(e))
        .toList();
  }
}
