import '../../domain/entities/dashboard_overview.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../demo/demo_data.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  @override
  Future<DashboardOverview> fetchOverview() async {
    return DashboardOverview(
      stats: DemoData.stats.map((item) => item.toEntity()).toList(),
      recentActivities: DemoData.activities
          .map((item) => item.toEntity())
          .toList(),
      recentProperties: DemoData.properties
          .take(3)
          .map((item) => item.toEntity())
          .toList(),
      recentTransactions: DemoData.transactions
          .take(3)
          .map((item) => item.toEntity())
          .toList(),
    );
  }
}
