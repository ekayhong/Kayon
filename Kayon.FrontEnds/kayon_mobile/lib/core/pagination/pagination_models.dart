import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Classe pour gérer l'état de la pagination
class PaginatedState<T> {
  final List<T> items;
  final int currentPage;
  final int totalPages;
  final bool isLoading;
  final bool hasMoreData;
  final String? error;
  final Exception? exception;

  const PaginatedState({
    required this.items,
    this.currentPage = 1,
    this.totalPages = 1,
    this.isLoading = false,
    this.hasMoreData = false,
    this.error,
    this.exception,
  });

  /// Copie l'état avec les paramètres spécifiés
  PaginatedState<T> copyWith({
    List<T>? items,
    int? currentPage,
    int? totalPages,
    bool? isLoading,
    bool? hasMoreData,
    String? error,
    Exception? exception,
  }) {
    return PaginatedState<T>(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      isLoading: isLoading ?? this.isLoading,
      hasMoreData: hasMoreData ?? this.hasMoreData,
      error: error ?? this.error,
      exception: exception ?? this.exception,
    );
  }

  /// Ajoute des items à la paginate actuelle
  PaginatedState<T> addItems(List<T> newItems) {
    return copyWith(
      items: [...items, ...newItems],
      hasMoreData: currentPage < totalPages,
    );
  }

  /// Réinitialise l'état
  PaginatedState<T> reset() {
    return PaginatedState<T>(
      items: [],
      currentPage: 1,
      totalPages: 1,
      isLoading: false,
      hasMoreData: false,
    );
  }
}

/// Classe de base pour la réponse paginée du backend
class PaginatedResponse<T> {
  final List<T> data;
  final int currentPage;
  final int totalPages;
  final int pageSize;
  final int totalItems;
  final bool hasNextPage;

  PaginatedResponse({
    required this.data,
    required this.currentPage,
    required this.totalPages,
    required this.pageSize,
    required this.totalItems,
    required this.hasNextPage,
  });

  /// Convertit une réponse JSON en PaginatedResponse
  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    final data =
        (json['data'] as List?)
            ?.map((item) => fromJsonT(item as Map<String, dynamic>))
            .toList() ??
        [];

    return PaginatedResponse(
      data: data,
      currentPage: json['currentPage'] ?? 1,
      totalPages: json['totalPages'] ?? 1,
      pageSize: json['pageSize'] ?? 10,
      totalItems: json['totalItems'] ?? 0,
      hasNextPage: json['hasNextPage'] ?? false,
    );
  }
}

/// Classe pour gérer les paramètres de pagination
class PaginationParams {
  final int page;
  final int pageSize;
  final String? sortBy;
  final bool sortDescending;
  final String? search;
  final Map<String, dynamic> filters;

  const PaginationParams({
    this.page = 1,
    this.pageSize = 10,
    this.sortBy,
    this.sortDescending = false,
    this.search,
    this.filters = const {},
  });

  /// Copie avec paramètres remplacés
  PaginationParams copyWith({
    int? page,
    int? pageSize,
    String? sortBy,
    bool? sortDescending,
    String? search,
    Map<String, dynamic>? filters,
  }) {
    return PaginationParams(
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
      sortBy: sortBy ?? this.sortBy,
      sortDescending: sortDescending ?? this.sortDescending,
      search: search ?? this.search,
      filters: filters ?? this.filters,
    );
  }

  /// Retourne les paramètres pour la page suivante
  PaginationParams nextPage() {
    return copyWith(page: page + 1);
  }

  /// Réinitialise à la première page
  PaginationParams reset() {
    return copyWith(page: 1);
  }

  /// Convertit en query params
  Map<String, String> toQueryParams() {
    final params = <String, String>{
      'page': page.toString(),
      'pageSize': pageSize.toString(),
    };

    if (sortBy != null) {
      params['sortBy'] = sortBy!;
      params['sortDescending'] = sortDescending.toString();
    }

    if (search != null && search!.isNotEmpty) {
      params['search'] = search!;
    }

    // Ajouter les filtres personnalisés
    filters.forEach((key, value) {
      if (value != null) {
        params['filter_$key'] = value.toString();
      }
    });

    return params;
  }
}

/// Interface pour les datasources paginées
abstract class PaginatedDatasource<T> {
  /// Récupère une page de données
  Future<PaginatedResponse<T>> getPage(PaginationParams params);
}

/// Base class abstraite pour les notifiers de pagination
/// Tous les notifiers de pagination doivent étendre cette classe
abstract class PaginationNotifierInterface<T>
    extends Notifier<PaginatedState<T>> {
  /// Charge la première page
  Future<void> loadFirstPage({
    String? search,
    String? sortBy,
    bool sortDescending = false,
    Map<String, dynamic> filters = const {},
  });

  /// Charge la page suivante
  Future<void> loadNextPage();

  /// Réinitialise l'état
  void reset();
}

/// Notifier pour gérer la pagination infinie
class InfinitePaginationNotifier<T> extends PaginationNotifierInterface<T> {
  final PaginatedDatasource<T> datasource;
  final int pageSize;

  InfinitePaginationNotifier({required this.datasource, this.pageSize = 10});

  @override
  PaginatedState<T> build() {
    return PaginatedState<T>(
      items: [],
      currentPage: 1,
      totalPages: 1,
      isLoading: false,
      hasMoreData: false,
    );
  }

  /// Paramètres de pagination actuels
  late PaginationParams _params = PaginationParams(pageSize: pageSize);

  /// Charge la première page (réinitialise)
  @override
  Future<void> loadFirstPage({
    String? search,
    String? sortBy,
    bool sortDescending = false,
    Map<String, dynamic> filters = const {},
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      _params = PaginationParams(
        page: 1,
        pageSize: pageSize,
        search: search,
        sortBy: sortBy,
        sortDescending: sortDescending,
        filters: filters,
      );

      final response = await datasource.getPage(_params);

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

  /// Charge la page suivante
  @override
  Future<void> loadNextPage() async {
    if (!state.hasMoreData || state.isLoading) return;

    state = state.copyWith(isLoading: true);

    try {
      _params = _params.nextPage();
      final response = await datasource.getPage(_params);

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

  /// Réinitialise l'état
  @override
  void reset() {
    state = state.reset();
    _params = PaginationParams(pageSize: pageSize);
  }

  /// Met à jour les filtres et recharge la première page
  Future<void> updateFilters(Map<String, dynamic> filters) async {
    _params = _params.copyWith(filters: filters, page: 1);
    await loadFirstPage(
      search: _params.search,
      sortBy: _params.sortBy,
      sortDescending: _params.sortDescending,
      filters: filters,
    );
  }

  /// Recherche et recharge la première page
  Future<void> search(String query) async {
    _params = _params.copyWith(search: query, page: 1);
    await loadFirstPage(search: query);
  }
}

/// Note: Use concrete providers (propertyPaginationProvider, agencyPaginationProvider, etc.)
/// instead of this generic factory, as Riverpod 3.x doesn't support generic family providers
