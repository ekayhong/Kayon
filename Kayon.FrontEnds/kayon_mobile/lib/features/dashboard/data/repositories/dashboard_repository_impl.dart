import '../../domain/entities/dashboard_stats.dart';
import '../../domain/entities/dashboard_snapshot.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_remote_datasource.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDatasource remoteDatasource;

  DashboardRepositoryImpl(this.remoteDatasource);

  @override
  Future<DashboardStats> getDashboardStats({String? agencyId}) async {
    return await remoteDatasource.getDashboardStats(agencyId: agencyId);
  }

  @override
  Future<DashboardSnapshot> getSnapshot() async {
    return await remoteDatasource.getSnapshot();
  }

  @override
  Future<List<OpportunityMatch>> getOpportunities({int limit = 10}) async {
    return await remoteDatasource.getOpportunities(limit: limit);
  }

  @override
  Future<List<DashboardAlert>> getAlerts({int limit = 20}) async {
    return await remoteDatasource.getAlerts(limit: limit);
  }
}
