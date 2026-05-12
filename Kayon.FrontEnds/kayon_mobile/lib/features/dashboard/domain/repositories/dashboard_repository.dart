import '../entities/dashboard_stats.dart';
import '../entities/dashboard_snapshot.dart';

abstract class DashboardRepository {
  Future<DashboardStats> getDashboardStats({String? agencyId});
  Future<DashboardSnapshot> getSnapshot();
  Future<List<OpportunityMatch>> getOpportunities({int limit = 10});
  Future<List<DashboardAlert>> getAlerts({int limit = 20});
}
