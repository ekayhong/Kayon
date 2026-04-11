import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/services/dio_service.dart';
import '../../../../core/cache/cache_config.dart';
import '../../../../core/pagination/pagination_models.dart';
import '../../data/agency_remote_datasource.dart';
import '../../data/address_lookup_remote_datasource.dart';
import '../../data/agency_repository_impl.dart';
import '../../data/datasources/agency_paginated_datasource.dart';
import '../../domain/entities/address.dart' as agency_address;
import '../../domain/usecases/agency_usecases.dart';

// Imports pour les utilisateurs d'agence
import '../../../user/data/datasources/user_remote_datasource.dart';
import '../../../user/data/models/user_model.dart';
import '../../../user/data/repositories/user_repository.dart';
import '../../../user/domain/usecases/get_agency_users_usecase.dart';

final agencyDatasourceProvider = Provider((ref) {
  final dio = getIt<DioService>().client;
  return AgencyRemoteDatasource(dio);
});

final addressLookupDatasourceProvider = Provider((ref) {
  final dio = getIt<DioService>().client;
  return AddressLookupRemoteDatasource(dio);
});

final agencyRepositoryProvider = Provider((ref) {
  final datasource = ref.watch(agencyDatasourceProvider);
  return AgencyRepositoryImpl(datasource);
});

final getAgenciesUsecaseProvider = Provider((ref) {
  final repository = ref.watch(agencyRepositoryProvider);
  return GetAgencies(repository);
});

final updateAgencyUsecaseProvider = Provider((ref) {
  final repository = ref.watch(agencyRepositoryProvider);
  return UpdateAgency(repository);
});

final agenciesProvider = FutureProvider.autoDispose
    .family<List<agency_address.Agency>, String?>((ref, search) async {
      // Cache pendant la durée configurée pour les listes
      final timer = Timer(CacheConfig.listCacheDuration, () {
        ref.invalidateSelf();
      });
      ref.onDispose(() => timer.cancel());

      final usecase = ref.watch(getAgenciesUsecaseProvider);
      return usecase(page: 1, search: search);
    });

final selectedAgencyIdProvider =
    NotifierProvider<SelectedAgencyIdNotifier, String?>(
      SelectedAgencyIdNotifier.new,
    );

class SelectedAgencyIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setAgencyId(String? id) {
    state = id;
  }

  void clear() {
    state = null;
  }
}

final selectedAgencyProvider = FutureProvider<agency_address.Agency?>((
  ref,
) async {
  final id = ref.watch(selectedAgencyIdProvider);
  if (id == null) return null;
  final repository = ref.watch(agencyRepositoryProvider);
  return GetAgency(repository)(id);
});

// Provider avec cache pour le détail d'une agence
final agencyDetailProvider = FutureProvider.autoDispose
    .family<agency_address.Agency, String>((ref, id) async {
      // Cache pendant la durée configurée pour les détails
      final timer = Timer(CacheConfig.detailCacheDuration, () {
        ref.invalidateSelf();
      });
      ref.onDispose(() => timer.cancel());

      final repository = ref.watch(agencyRepositoryProvider);
      return GetAgency(repository)(id);
    });

// User providers for agency users
final agencyUserDatasourceProvider = Provider((ref) {
  final dio = getIt<DioService>().client;
  return UserRemoteDatasource(dio);
});

final agencyUserRepositoryProvider = Provider((ref) {
  final datasource = ref.watch(agencyUserDatasourceProvider);
  return UserRepositoryImpl(datasource);
});

final getAgencyUsersUsecaseProvider = Provider((ref) {
  final repository = ref.watch(agencyUserRepositoryProvider);
  return GetAgencyUsersUseCase(repository);
});

final agencyUsersProvider = FutureProvider.autoDispose
    .family<List<User>, String>((ref, agencyId) async {
      // Cache pendant la durée configurée pour les listes
      final timer = Timer(CacheConfig.listCacheDuration, () {
        ref.invalidateSelf();
      });
      ref.onDispose(() => timer.cancel());

      final usecase = ref.watch(getAgencyUsersUsecaseProvider);
      return usecase(agencyId: agencyId);
    });

// ============================================================================
// PAGINATION INFINIE - Phase 3
// ============================================================================

/// Provider pour la datasource paginée des agences
final agencyPaginatedDatasourceProvider = Provider<AgencyPaginatedDatasource>((
  ref,
) {
  final remoteDatasource = AgencyRemoteDatasource(getIt<DioService>().client);
  return AgencyPaginatedDatasource(remoteDatasource);
});

/// Provider pour la pagination infinie des agences
final agencyPaginationProvider =
    NotifierProvider<
      AgencyPaginationNotifier,
      PaginatedState<PaginationAgency>
    >(AgencyPaginationNotifier.new);

class AgencyPaginationNotifier
    extends PaginationNotifierInterface<PaginationAgency> {
  @override
  PaginatedState<PaginationAgency> build() {
    return PaginatedState<PaginationAgency>(
      items: [],
      currentPage: 1,
      totalPages: 1,
      isLoading: false,
      hasMoreData: false,
    );
  }

  @override
  Future<void> loadFirstPage({
    String? search,
    String? sortBy,
    bool sortDescending = false,
    Map<String, dynamic> filters = const {},
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final datasource = ref.watch(agencyPaginatedDatasourceProvider);
      final params = PaginationParams(
        page: 1,
        pageSize: 10,
        search: search,
        sortBy: sortBy,
        sortDescending: sortDescending,
        filters: filters,
      );
      final response = await datasource.getPage(params);
      state = PaginatedState(
        items: response.data,
        currentPage: response.currentPage,
        totalPages: response.totalPages,
        isLoading: false,
        hasMoreData: response.hasNextPage,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
        exception: e is Exception ? e : Exception(e.toString()),
      );
    }
  }

  @override
  Future<void> loadNextPage() async {
    if (!state.hasMoreData || state.isLoading) return;
    state = state.copyWith(isLoading: true);
    try {
      final datasource = ref.watch(agencyPaginatedDatasourceProvider);
      final params = PaginationParams(
        page: state.currentPage + 1,
        pageSize: 10,
      );
      final response = await datasource.getPage(params);
      state = PaginatedState(
        items: [...state.items, ...response.data],
        currentPage: response.currentPage,
        totalPages: response.totalPages,
        isLoading: false,
        hasMoreData: response.hasNextPage,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
        exception: e is Exception ? e : Exception(e.toString()),
      );
    }
  }

  @override
  void reset() {
    state = state.reset();
  }
}
