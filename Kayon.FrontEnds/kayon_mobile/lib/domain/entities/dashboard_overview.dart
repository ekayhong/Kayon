import 'activity_item.dart';
import 'dashboard_stat.dart';
import 'property.dart';
import 'transaction.dart';

class DashboardOverview {
  const DashboardOverview({
    required this.stats,
    required this.recentActivities,
    required this.recentProperties,
    required this.recentTransactions,
  });

  final List<DashboardStat> stats;
  final List<ActivityItem> recentActivities;
  final List<Property> recentProperties;
  final List<Transaction> recentTransactions;
}
