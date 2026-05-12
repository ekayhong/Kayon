import '../../domain/entities/dashboard_stat.dart';

class DashboardStatModel {
  const DashboardStatModel({
    required this.label,
    required this.value,
    required this.delta,
  });

  final String label;
  final String value;
  final String delta;

  DashboardStat toEntity() {
    return DashboardStat(label: label, value: value, delta: delta);
  }
}
