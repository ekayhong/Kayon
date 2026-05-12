import '../entities/dashboard_overview.dart';
import '../repositories/dashboard_repository.dart';

class GetDashboardOverview {
  GetDashboardOverview(this._repository);

  final DashboardRepository _repository;

  Future<DashboardOverview> call() => _repository.fetchOverview();
}
