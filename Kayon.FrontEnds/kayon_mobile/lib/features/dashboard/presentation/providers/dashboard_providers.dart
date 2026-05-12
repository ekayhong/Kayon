import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../../domain/usecases/get_dashboard_stats.dart';
import '../../data/repositories/dashboard_repository_impl.dart';
import '../../data/datasources/dashboard_remote_datasource.dart';
import '../../../../core/services/dio_service.dart';
import '../../../../core/di/service_locator.dart';
import '../../../property/domain/repositories/property_repository.dart';
import '../../../agency/presentation/providers/agency_context_provider.dart';
import '../../data/models/property_location.dart';

final dashboardRepositoryProvider = Provider((ref) {
  final dio = getIt<DioService>().client;
  final datasource = DashboardRemoteDatasource(dio);
  return DashboardRepositoryImpl(datasource);
});

// Provider avec cache pour les stats du dashboard
// ⚠️ Réactif au changement d'agence
final dashboardStatsProvider = FutureProvider.autoDispose<DashboardStats>((
  ref,
) async {
  final repository = ref.watch(dashboardRepositoryProvider);
  final currentAgencyId = ref.watch(currentAgencyProvider);

  if (kDebugMode) {
    debugPrint(
      'Dashboard: loading stats for agencyId=${currentAgencyId ?? "ALL"}',
    );
  }

  final usecase = GetDashboardStats(repository);
  final result = await usecase(agencyId: currentAgencyId);

  if (kDebugMode) {
    debugPrint(
      'Dashboard: stats loaded (properties=${result.totalProperties}, contacts=${result.totalContacts})',
    );
  }

  return result;
});

// Provider pour les localisations des biens
// ⚠️ OPTIMISÉ: Charge seulement les données nécessaires pour la carte
final propertyLocationsProvider =
    FutureProvider.autoDispose<List<PropertyLocation>>((ref) async {
      try {
        final propertyRepo = getIt<PropertyRepository>();
        if (kDebugMode) {
          debugPrint('Dashboard: loading property locations');
        }

        // Charger seulement 100 propriétés max pour la carte
        final result = await propertyRepo.getProperties(
          page: 1,
          pageSize: 100,
        );
        final properties = result['properties'] as List<dynamic>;
        if (kDebugMode) {
          debugPrint(
            'Dashboard: loaded ${properties.length} properties for map locations',
          );
        }

        // Grouper par ville
        final cityCount = <String, int>{};
        for (var property in properties) {
          final city = property.city ?? '';
          if (city.isNotEmpty) {
            cityCount[city] = (cityCount[city] ?? 0) + 1;
          }
        }

        if (kDebugMode) {
          debugPrint(
            'Dashboard: grouped locations across ${cityCount.length} cities',
          );
        }
        return cityCount.entries
            .map((e) => PropertyLocation(city: e.key, count: e.value))
            .toList();
      } catch (e, stack) {
        if (kDebugMode) {
          debugPrint('Dashboard: propertyLocationsProvider error: $e');
          debugPrint('Dashboard: propertyLocationsProvider stack: $stack');
        }
        rethrow;
      }
    });
