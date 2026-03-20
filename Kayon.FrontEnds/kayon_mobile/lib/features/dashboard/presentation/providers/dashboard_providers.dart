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

  debugPrint(
    '📊 Dashboard: currentAgencyProvider value = ${currentAgencyId ?? "NULL"}',
  );
  debugPrint(
    '📊 Dashboard: Chargement des stats pour agencyId: ${currentAgencyId ?? "ALL"}',
  );

  final usecase = GetDashboardStats(repository);
  final result = await usecase(agencyId: currentAgencyId);

  debugPrint(
    '📊 Dashboard: Stats reçues - Properties: ${result.totalProperties}, Contacts: ${result.totalContacts}',
  );

  return result;
});

// Provider pour les localisations des biens
// ⚠️ OPTIMISÉ: Charge seulement les données nécessaires pour la carte
final propertyLocationsProvider =
    FutureProvider.autoDispose<List<PropertyLocation>>((ref) async {
      try {
        final propertyRepo = getIt<PropertyRepository>();
        debugPrint('🏠 Chargement des localisations...');

        // Charger seulement 500 propriétés max pour la carte
        final result = await propertyRepo.getProperties(page: 1, pageSize: 500);
        final properties = result['properties'] as List<dynamic>;
        debugPrint('✅ ${properties.length} propriétés chargées pour la carte');

        // Grouper par ville
        final cityCount = <String, int>{};
        for (var property in properties) {
          final city = property.city ?? '';
          if (city.isNotEmpty) {
            cityCount[city] = (cityCount[city] ?? 0) + 1;
          }
        }

        debugPrint('📍 ${cityCount.length} villes trouvées');
        return cityCount.entries
            .map((e) => PropertyLocation(city: e.key, count: e.value))
            .toList();
      } catch (e, stack) {
        debugPrint('❌ Erreur dans propertyLocationsProvider: $e');
        debugPrint('Stack: $stack');
        rethrow;
      }
    });
