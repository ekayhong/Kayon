import '../entities/dashboard_snapshot.dart';
import '../repositories/dashboard_repository.dart';

class GetDashboardSnapshotUseCase {
  final DashboardRepository repository;

  GetDashboardSnapshotUseCase(this.repository);

  Future<DashboardSnapshot> call() {
    return repository.getSnapshot();
  }
}
