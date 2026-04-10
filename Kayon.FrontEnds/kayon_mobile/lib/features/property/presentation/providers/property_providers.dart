import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/usecases/get_properties.dart';
import '../../domain/usecases/get_property_by_id.dart';
import '../../domain/usecases/create_property.dart';
import '../../domain/usecases/update_property.dart';
import '../../domain/entities/property.dart';
import '../../data/repositories/property_repository_impl.dart';
import '../../data/datasources/property_remote_datasource.dart';
import '../../data/datasources/property_paginated_datasource.dart';
import '../../data/datasources/media_remote_datasource.dart';
import '../../../../core/services/dio_service.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/cache/cache_config.dart';
import '../../../../core/pagination/pagination_models.dart';
import '../../../agency/presentation/providers/agency_context_provider.dart';
import '../all_properties_screen.dart';
import 'property_table_settings_provider.dart';

Future<Map<String, dynamic>> _fetchPropertiesWithTransactionFilters({
  required GetProperties usecase,
  required Set<TransactionType> transactionFilters,
  required int page,
  required int pageSize,
  String? agencyId,
  PropertyStatus? status,
  double? minPrice,
  double? maxPrice,
  String? city,
  int? minRooms,
  int? minBedrooms,
  double? minArea,
  List<PropertyType>? propertyTypes,
}) async {
  const allTransactionTypes = {
    TransactionType.sale,
    TransactionType.rental,
    TransactionType.lifeAnnuity,
    TransactionType.bareOwnership,
    TransactionType.usufructSale,
  };

  final isAllTransactionsSelected =
      transactionFilters.length == allTransactionTypes.length &&
      transactionFilters.containsAll(allTransactionTypes);

  if (transactionFilters.isEmpty) {
    return usecase(
      page: page,
      pageSize: pageSize,
      agencyId: agencyId,
      transactionType: null,
      status: status,
      minPrice: minPrice,
      maxPrice: maxPrice,
      city: city,
      minRooms: minRooms,
      minBedrooms: minBedrooms,
      minArea: minArea,
      propertyTypes: propertyTypes,
    );
  }

  // Si toutes les transactions sont cochées, on considère cela comme "Tous".
  if (isAllTransactionsSelected) {
    return usecase(
      page: page,
      pageSize: pageSize,
      agencyId: agencyId,
      transactionType: null,
      status: status,
      minPrice: minPrice,
      maxPrice: maxPrice,
      city: city,
      minRooms: minRooms,
      minBedrooms: minBedrooms,
      minArea: minArea,
      propertyTypes: propertyTypes,
    );
  }

  if (transactionFilters.length == 1) {
    return usecase(
      page: page,
      pageSize: pageSize,
      agencyId: agencyId,
      transactionType: transactionFilters.first,
      status: status,
      minPrice: minPrice,
      maxPrice: maxPrice,
      city: city,
      minRooms: minRooms,
      minBedrooms: minBedrooms,
      minArea: minArea,
      propertyTypes: propertyTypes,
    );
  }

  final calls = transactionFilters.map((type) {
    return usecase(
      page: page,
      pageSize: pageSize,
      agencyId: agencyId,
      transactionType: type,
      status: status,
      minPrice: minPrice,
      maxPrice: maxPrice,
      city: city,
      minRooms: minRooms,
      minBedrooms: minBedrooms,
      minArea: minArea,
      propertyTypes: propertyTypes,
    );
  }).toList();

  final results = await Future.wait(calls);
  final mergedProperties = <dynamic>[];
  var totalCount = 0;

  for (final result in results) {
    mergedProperties.addAll(result['properties'] as List? ?? const []);
    totalCount += result['totalCount'] as int? ?? 0;
  }

  return {'properties': mergedProperties, 'totalCount': totalCount};
}

final propertyRepositoryProvider = Provider((ref) {
  final dio = getIt<DioService>().client;
  final datasource = PropertyRemoteDatasource(dio);
  return PropertyRepositoryImpl(datasource);
});

final propertyRemoteDatasourceProvider = Provider<PropertyRemoteDatasource>((
  ref,
) {
  final dio = getIt<DioService>().client;
  return PropertyRemoteDatasource(dio);
});

final mediaRemoteDatasourceProvider = Provider((ref) {
  final dio = getIt<DioService>().client;
  return MediaRemoteDatasource(dio);
});

final getPropertiesUseCaseProvider = Provider((ref) {
  final repository = ref.watch(propertyRepositoryProvider);
  return GetProperties(repository);
});

final createPropertyUseCaseProvider = Provider((ref) {
  final repository = ref.watch(propertyRepositoryProvider);
  return CreateProperty(repository);
});

final updatePropertyUseCaseProvider = Provider((ref) {
  final repository = ref.watch(propertyRepositoryProvider);
  return UpdateProperty(repository);
});

final getPropertyByIdUseCaseProvider = Provider((ref) {
  final repository = ref.watch(propertyRepositoryProvider);
  return GetPropertyById(repository);
});

// Provider avec cache conforme aux best practices pour le détail d'une propriété
final propertyDetailProvider = FutureProvider.autoDispose
    .family<Property, String>((ref, propertyId) async {
      // Cache pendant la durée configurée (généralement 10 minutes)
      final timer = Timer(CacheConfig.detailCacheDuration, () {
        ref.invalidateSelf();
      });
      ref.onDispose(() => timer.cancel());

      final usecase = ref.watch(getPropertyByIdUseCaseProvider);
      return await usecase(propertyId);
    });

// Provider avec cache pour les propriétés à vendre - SANS PAGINATION
final salePropertiesProvider = FutureProvider.autoDispose<Map<String, dynamic>>((
  ref,
) async {
  // Pas de cache timer - le provider se recharge automatiquement quand les dépendances changent
  final usecase = ref.watch(getPropertiesUseCaseProvider);
  final currentAgencyId = ref.watch(currentAgencyProvider);

  final result = await usecase(
    transactionType: TransactionType.sale,
    page: 1,
    pageSize: 50,
    agencyId: currentAgencyId,
  );

  return result;
});

// Provider avec cache pour les propriétés en location - SANS PAGINATION
final rentalPropertiesProvider = FutureProvider.autoDispose<Map<String, dynamic>>((
  ref,
) async {
  // Pas de cache timer - le provider se recharge automatiquement quand les dépendances changent
  final usecase = ref.watch(getPropertiesUseCaseProvider);
  final currentAgencyId = ref.watch(currentAgencyProvider);

  final result = await usecase(
    transactionType: TransactionType.rental,
    page: 1,
    pageSize: 50,
    agencyId: currentAgencyId,
  );

  return result;
});

// Provider avec cache pour toutes les propriétés (avec filtres) - SANS PAGINATION
final allPropertiesProvider = FutureProvider.autoDispose<Map<String, dynamic>>((
  ref,
) async {
  // Pas de cache timer - le provider se recharge automatiquement quand les dépendances changent
  final usecase = ref.watch(getPropertiesUseCaseProvider);
  final currentAgencyId = ref.watch(currentAgencyProvider);
  final transactionFilters = ref.watch(transactionFiltersProvider);
  final propertyTypes = ref.watch(propertyTypeFiltersProvider);
  final advancedFilters = ref.watch(propertyTableFiltersProvider);

  // Convertir les types de propriétés en PropertyStatus si nécessaire
  PropertyStatus? status;
  if (advancedFilters.status != null) {
    switch (advancedFilters.status!.toLowerCase()) {
      case 'available':
        status = PropertyStatus.available;
        break;
      case 'sold':
        status = PropertyStatus.sold;
        break;
      case 'rented':
        status = PropertyStatus.rented;
        break;
    }
  }

  final result = await _fetchPropertiesWithTransactionFilters(
    usecase: usecase,
    transactionFilters: transactionFilters,
    page: 1,
    pageSize: 100, // Pagination raisonnable
    agencyId: currentAgencyId,
    status: status,
    minPrice: advancedFilters.minPrice,
    maxPrice: advancedFilters.maxPrice,
    city: advancedFilters.city,
    minRooms: advancedFilters.minRooms,
    minBedrooms: advancedFilters.minBedrooms,
    minArea: advancedFilters.minArea,
    propertyTypes: _mapPropertyTypesFromKeys(propertyTypes),
  );

  return result;
});

// Provider pour les biens en vente (Sale + LifeAnnuity) - SANS PAGINATION
final saleAndLifeAnnuityPropertiesProvider =
    FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
      final usecase = ref.watch(getPropertiesUseCaseProvider);
      final currentAgencyId = ref.watch(currentAgencyProvider);

      // Récupérer les deux types séparément et les combiner
      final saleResult = await usecase(
        transactionType: TransactionType.sale,
        page: 1,
        pageSize: 50,
        agencyId: currentAgencyId,
      );

      final lifeAnnuityResult = await usecase(
        transactionType: TransactionType.lifeAnnuity,
        page: 1,
        pageSize: 50,
        agencyId: currentAgencyId,
      );

      // Combiner les résultats
      final saleProperties = saleResult['properties'] as List? ?? [];
      final lifeAnnuityProperties =
          lifeAnnuityResult['properties'] as List? ?? [];
      final combinedProperties = [...saleProperties, ...lifeAnnuityProperties];

      final totalCount =
          (saleResult['totalCount'] as int? ?? 0) +
          (lifeAnnuityResult['totalCount'] as int? ?? 0);

      return {'properties': combinedProperties, 'totalCount': totalCount};
    });

// ============================================================================
// PAGINATION INFINIE - Phase 3
// ============================================================================

/// Provider pour la datasource paginée
final propertyPaginatedDatasourceProvider =
    Provider<PropertyPaginatedDatasource>((ref) {
      final remoteDatasource = PropertyRemoteDatasource(
        getIt<DioService>().client,
      );
      return PropertyPaginatedDatasource(remoteDatasource);
    });

/// Provider pour la pagination infinie des propriétés
/// Utilisation: ref.watch(propertyPaginationProvider)
/// Notifier: ref.read(propertyPaginationProvider.notifier)
final propertyPaginationProvider =
    NotifierProvider<PropertyPaginationNotifier, PaginatedState<Property>>(
      PropertyPaginationNotifier.new,
    );

class PropertyPaginationNotifier extends PaginationNotifierInterface<Property> {
  String? _activeSearch;
  String? _activeSortBy;
  bool _activeSortDescending = false;
  Map<String, dynamic> _activeFilters = const {};

  @override
  PaginatedState<Property> build() {
    return PaginatedState<Property>(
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
    _activeSearch = search;
    _activeSortBy = sortBy;
    _activeSortDescending = sortDescending;
    _activeFilters = Map<String, dynamic>.from(filters);

    state = state.copyWith(isLoading: true, error: null);
    try {
      final datasource = ref.watch(propertyPaginatedDatasourceProvider);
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
      final datasource = ref.watch(propertyPaginatedDatasourceProvider);
      final params = PaginationParams(
        page: state.currentPage + 1,
        pageSize: 10,
        search: _activeSearch,
        sortBy: _activeSortBy,
        sortDescending: _activeSortDescending,
        filters: _activeFilters,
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

// ============================================================================
// PAGINATION INFINIE pour toutes les propriétés
// ============================================================================

class PropertyPaginationState {
  final List<dynamic> properties; // PropertyListItem
  final int totalCount;
  final int currentPage;
  final bool isLoading;
  final bool hasMoreData;
  final String? error;

  const PropertyPaginationState({
    required this.properties,
    required this.totalCount,
    required this.currentPage,
    required this.isLoading,
    required this.hasMoreData,
    this.error,
  });

  PropertyPaginationState copyWith({
    List<dynamic>? properties,
    int? totalCount,
    int? currentPage,
    bool? isLoading,
    bool? hasMoreData,
    String? error,
  }) {
    return PropertyPaginationState(
      properties: properties ?? this.properties,
      totalCount: totalCount ?? this.totalCount,
      currentPage: currentPage ?? this.currentPage,
      isLoading: isLoading ?? this.isLoading,
      hasMoreData: hasMoreData ?? this.hasMoreData,
      error: error ?? this.error,
    );
  }
}

final allPropertiesPaginationProvider =
    NotifierProvider<AllPropertiesPaginationNotifier, PropertyPaginationState>(
      AllPropertiesPaginationNotifier.new,
    );

class AllPropertiesPaginationNotifier
    extends Notifier<PropertyPaginationState> {
  static const int _pageSize = 100;

  @override
  PropertyPaginationState build() {
    ref.listen(currentAgencyProvider, (previous, next) {
      if (previous != next) {
        reset();
      }
    });

    ref.listen(transactionFiltersProvider, (previous, next) {
      if (previous != next) {
        reset();
      }
    });

    ref.listen(propertyTypeFiltersProvider, (previous, next) {
      if (previous != next) {
        reset();
      }
    });

    ref.listen(propertyTableFiltersProvider, (previous, next) {
      if (previous != next) {
        reset();
      }
    });

    // Charger automatiquement la première page au démarrage
    Future.microtask(() => loadFirstPage());

    return const PropertyPaginationState(
      properties: [],
      totalCount: 0,
      currentPage: 0,
      isLoading: false,
      hasMoreData: true,
    );
  }

  Future<void> loadFirstPage() async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final usecase = ref.read(getPropertiesUseCaseProvider);
      final currentAgencyId = ref.read(currentAgencyProvider);
      final transactionFilters = ref.read(transactionFiltersProvider);
      final propertyTypes = ref.read(propertyTypeFiltersProvider);
      final advancedFilters = ref.read(propertyTableFiltersProvider);

      PropertyStatus? status;
      if (advancedFilters.status != null) {
        switch (advancedFilters.status!.toLowerCase()) {
          case 'available':
            status = PropertyStatus.available;
            break;
          case 'sold':
            status = PropertyStatus.sold;
            break;
          case 'rented':
            status = PropertyStatus.rented;
            break;
        }
      }

      final result = await _fetchPropertiesWithTransactionFilters(
        usecase: usecase,
        transactionFilters: transactionFilters,
        page: 1,
        pageSize: _pageSize,
        agencyId: currentAgencyId,
        status: status,
        minPrice: advancedFilters.minPrice,
        maxPrice: advancedFilters.maxPrice,
        city: advancedFilters.city,
        minRooms: advancedFilters.minRooms,
        minBedrooms: advancedFilters.minBedrooms,
        minArea: advancedFilters.minArea,
        propertyTypes: _mapPropertyTypes(propertyTypes),
      );

      final properties = result['properties'] as List? ?? [];
      final totalCount = result['totalCount'] as int? ?? 0;

      state = PropertyPaginationState(
        properties: properties,
        totalCount: totalCount,
        currentPage: 1,
        isLoading: false,
        hasMoreData: properties.length < totalCount,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadNextPage() async {
    if (!state.hasMoreData || state.isLoading) return;

    state = state.copyWith(isLoading: true);

    try {
      final usecase = ref.read(getPropertiesUseCaseProvider);
      final currentAgencyId = ref.read(currentAgencyProvider);
      final transactionFilters = ref.read(transactionFiltersProvider);
      final propertyTypes = ref.read(propertyTypeFiltersProvider);
      final advancedFilters = ref.read(propertyTableFiltersProvider);

      PropertyStatus? status;
      if (advancedFilters.status != null) {
        switch (advancedFilters.status!.toLowerCase()) {
          case 'available':
            status = PropertyStatus.available;
            break;
          case 'sold':
            status = PropertyStatus.sold;
            break;
          case 'rented':
            status = PropertyStatus.rented;
            break;
        }
      }

      final result = await _fetchPropertiesWithTransactionFilters(
        usecase: usecase,
        transactionFilters: transactionFilters,
        page: state.currentPage + 1,
        pageSize: _pageSize,
        agencyId: currentAgencyId,
        status: status,
        minPrice: advancedFilters.minPrice,
        maxPrice: advancedFilters.maxPrice,
        city: advancedFilters.city,
        minRooms: advancedFilters.minRooms,
        minBedrooms: advancedFilters.minBedrooms,
        minArea: advancedFilters.minArea,
        propertyTypes: _mapPropertyTypes(propertyTypes),
      );

      final newProperties = result['properties'] as List? ?? [];
      final totalCount = result['totalCount'] as int? ?? 0;

      final allProperties = [...state.properties, ...newProperties];

      state = PropertyPaginationState(
        properties: allProperties,
        totalCount: totalCount,
        currentPage: state.currentPage + 1,
        isLoading: false,
        hasMoreData: allProperties.length < totalCount,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void reset() {
    state = const PropertyPaginationState(
      properties: [],
      totalCount: 0,
      currentPage: 0,
      isLoading: false,
      hasMoreData: true,
    );
    loadFirstPage();
  }

  List<PropertyType> _mapPropertyTypes(Set<String> selectedTypes) {
    final mapped = <PropertyType>[];
    for (final type in selectedTypes) {
      switch (type) {
        case 'apartment':
          mapped.add(PropertyType.apartment);
          break;
        case 'house':
          mapped.add(PropertyType.house);
          break;
        case 'land':
          mapped.add(PropertyType.land);
          break;
        case 'commercial':
          mapped.add(PropertyType.commercial);
          break;
        case 'parking':
          mapped.add(PropertyType.parking);
          break;
        case 'building':
          mapped.add(PropertyType.building);
          break;
        case 'office':
          mapped.add(PropertyType.office);
          break;
        case 'other':
          mapped.add(PropertyType.other);
          break;
      }
    }
    return mapped;
  }
}

List<PropertyType> _mapPropertyTypesFromKeys(Set<String> selectedTypes) {
  final mapped = <PropertyType>[];
  for (final type in selectedTypes) {
    switch (type) {
      case 'apartment':
        mapped.add(PropertyType.apartment);
        break;
      case 'house':
        mapped.add(PropertyType.house);
        break;
      case 'land':
        mapped.add(PropertyType.land);
        break;
      case 'commercial':
        mapped.add(PropertyType.commercial);
        break;
      case 'parking':
        mapped.add(PropertyType.parking);
        break;
      case 'building':
        mapped.add(PropertyType.building);
        break;
      case 'office':
        mapped.add(PropertyType.office);
        break;
      case 'other':
        mapped.add(PropertyType.other);
        break;
    }
  }
  return mapped;
}

/// Provider pour pagination des propriétés à vendre
final salePaginationProvider =
    NotifierProvider<SalePaginationNotifier, PaginatedState<Property>>(
      SalePaginationNotifier.new,
    );

class SalePaginationNotifier extends Notifier<PaginatedState<Property>> {
  @override
  PaginatedState<Property> build() {
    return PaginatedState<Property>(
      items: [],
      currentPage: 1,
      totalPages: 1,
      isLoading: false,
      hasMoreData: false,
    );
  }

  Future<void> loadFirstPage({
    String? search,
    String? sortBy,
    bool sortDescending = false,
    Map<String, dynamic> filters = const {},
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final datasource = ref.watch(propertyPaginatedDatasourceProvider);
      final params = PaginationParams(
        page: 1,
        pageSize: 10,
        search: search,
        sortBy: sortBy,
        sortDescending: sortDescending,
        filters: {...filters, 'transactionType': 'sale'},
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
}

/// Provider pour pagination des propriétés en location
final rentalPaginationProvider =
    NotifierProvider<RentalPaginationNotifier, PaginatedState<Property>>(
      RentalPaginationNotifier.new,
    );

class RentalPaginationNotifier extends Notifier<PaginatedState<Property>> {
  @override
  PaginatedState<Property> build() {
    return PaginatedState<Property>(
      items: [],
      currentPage: 1,
      totalPages: 1,
      isLoading: false,
      hasMoreData: false,
    );
  }

  Future<void> loadFirstPage({
    String? search,
    String? sortBy,
    bool sortDescending = false,
    Map<String, dynamic> filters = const {},
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final datasource = ref.watch(propertyPaginatedDatasourceProvider);
      final params = PaginationParams(
        page: 1,
        pageSize: 10,
        search: search,
        sortBy: sortBy,
        sortDescending: sortDescending,
        filters: {...filters, 'transactionType': 'rental'},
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
}
