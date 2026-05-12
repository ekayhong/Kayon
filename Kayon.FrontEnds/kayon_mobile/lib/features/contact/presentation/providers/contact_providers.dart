import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/contact.dart';
import '../../domain/usecases/get_contacts_usecase.dart';
import '../../domain/usecases/get_contact_by_id_usecase.dart';
import '../../domain/usecases/create_contact_usecase.dart';
import '../../domain/usecases/update_contact_usecase.dart';
import '../../domain/usecases/add_interaction_usecase.dart';
import '../../domain/usecases/delete_interaction_usecase.dart';
import '../../domain/usecases/reserve_contact_reference_usecase.dart';
import '../../data/repositories/contact_repository_impl.dart';
import '../../data/datasources/contact_remote_datasource.dart';
import '../../../../core/services/dio_service.dart';
import '../../../../core/di/service_locator.dart';
import '../../../agency/presentation/providers/agency_context_provider.dart'; // Import du provider d'agence

enum ContactTypeFilter {
  owner,
  buyer,
  tenant,
  seller,
  investor,
  notary,
  propertyManager,
}

final contactTypeFiltersProvider =
    NotifierProvider<ContactTypeFiltersNotifier, Set<ContactTypeFilter>>(
      ContactTypeFiltersNotifier.new,
    );

class ContactTypeFiltersNotifier extends Notifier<Set<ContactTypeFilter>> {
  static const Set<ContactTypeFilter> _allTypes = {
    ContactTypeFilter.owner,
    ContactTypeFilter.buyer,
    ContactTypeFilter.tenant,
    ContactTypeFilter.seller,
    ContactTypeFilter.investor,
    ContactTypeFilter.notary,
    ContactTypeFilter.propertyManager,
  };

  @override
  Set<ContactTypeFilter> build() => {};

  void toggleFilter(ContactTypeFilter type) {
    final next = Set<ContactTypeFilter>.from(state);
    if (next.contains(type)) {
      next.remove(type);
    } else {
      next.add(type);
    }

    // Si tous les types sont sélectionnés, on revient à l'état "Tous".
    state = next.containsAll(_allTypes) ? {} : next;
  }

  void setAll() {
    state = {};
  }

  void clear() {
    state = {};
  }
}

String _contactTypeFilterToApiValue(ContactTypeFilter type) {
  switch (type) {
    case ContactTypeFilter.owner:
      return 'Owner';
    case ContactTypeFilter.buyer:
      return 'Buyer';
    case ContactTypeFilter.tenant:
      return 'Tenant';
    case ContactTypeFilter.seller:
      return 'Seller';
    case ContactTypeFilter.investor:
      return 'Investor';
    case ContactTypeFilter.notary:
      return 'Notary';
    case ContactTypeFilter.propertyManager:
      return 'PropertyManager';
  }
}

ContactRole _contactTypeFilterToRole(ContactTypeFilter type) {
  switch (type) {
    case ContactTypeFilter.owner:
      return ContactRole.owner;
    case ContactTypeFilter.buyer:
      return ContactRole.buyer;
    case ContactTypeFilter.tenant:
      return ContactRole.tenant;
    case ContactTypeFilter.seller:
      return ContactRole.seller;
    case ContactTypeFilter.investor:
      return ContactRole.investor;
    case ContactTypeFilter.notary:
      return ContactRole.notary;
    case ContactTypeFilter.propertyManager:
      return ContactRole.propertyManager;
  }
}

Future<Map<String, dynamic>> _fetchContactsWithTypeFilters({
  required GetContactsUseCase usecase,
  required Set<ContactTypeFilter> typeFilters,
  required int page,
  required int pageSize,
  String? agencyId,
}) async {
  const allTypes = {
    ContactTypeFilter.owner,
    ContactTypeFilter.buyer,
    ContactTypeFilter.tenant,
    ContactTypeFilter.seller,
    ContactTypeFilter.investor,
    ContactTypeFilter.notary,
    ContactTypeFilter.propertyManager,
  };

  final isAllTypesSelected =
      typeFilters.isEmpty ||
      (typeFilters.length == allTypes.length &&
          typeFilters.containsAll(allTypes));

  // Aucun filtre ou tous sélectionnés → une seule requête sans filtre type.
  if (isAllTypesSelected) {
    return usecase(
      page: page,
      pageSize: pageSize,
      agencyId: agencyId,
      contactType: null,
    );
  }

  // Un seul type → une seule requête ciblée.
  if (typeFilters.length == 1) {
    return usecase(
      page: page,
      pageSize: pageSize,
      agencyId: agencyId,
      contactType: _contactTypeFilterToApiValue(typeFilters.first),
    );
  }

  // Plusieurs types → une seule requête sans filtre + filtre client-side.
  // Évite N requêtes parallèles + 1 requête globale de borne.
  final result = await usecase(
    page: page,
    pageSize: pageSize,
    agencyId: agencyId,
    contactType: null,
  );

  final allContacts = result['contacts'] as List<Contact>? ?? const [];
  final filtered = allContacts.where((c) {
    return typeFilters.any(
      (f) => c.roles.contains(_contactTypeFilterToRole(f)),
    );
  }).toList();

  return {
    'contacts': filtered,
    'totalCount': result['totalCount'] as int? ?? 0,
  };
}

final contactRemoteDataSourceProvider = Provider((ref) {
  final dio = getIt<DioService>().client;
  return ContactRemoteDataSource(dio);
});

final contactRepositoryProvider = Provider((ref) {
  final datasource = ref.watch(contactRemoteDataSourceProvider);
  return ContactRepositoryImpl(datasource);
});

final getContactsUseCaseProvider = Provider((ref) {
  final repository = ref.watch(contactRepositoryProvider);
  return GetContactsUseCase(repository);
});

final getContactByIdUseCaseProvider = Provider((ref) {
  final repository = ref.watch(contactRepositoryProvider);
  return GetContactByIdUseCase(repository);
});

final createContactUseCaseProvider = Provider((ref) {
  final repository = ref.watch(contactRepositoryProvider);
  return CreateContactUseCase(repository);
});

final updateContactUseCaseProvider = Provider((ref) {
  final repository = ref.watch(contactRepositoryProvider);
  return UpdateContactUseCase(repository);
});

final addInteractionUseCaseProvider = Provider((ref) {
  final repository = ref.watch(contactRepositoryProvider);
  return AddInteractionUseCase(repository);
});

final deleteInteractionUseCaseProvider = Provider((ref) {
  final repository = ref.watch(contactRepositoryProvider);
  return DeleteInteractionUseCase(repository);
});

final reserveContactReferenceUseCaseProvider = Provider((ref) {
  final repository = ref.watch(contactRepositoryProvider);
  return ReserveContactReferenceUseCase(repository);
});

const int _contactsPageSize = 50;

// ⚠️ DEPRECATED: Ne plus utiliser cette fonction qui charge TOUS les contacts
// Utiliser plutôt la pagination infinie avec contactPaginationProvider
Future<Map<String, dynamic>> _fetchAllContacts(
  GetContactsUseCase usecase, {
  String? agencyId,
}) async {
  // Charger seulement la première page pour éviter les problèmes de performance
  final result = await usecase(
    page: 1,
    pageSize: _contactsPageSize,
    agencyId: agencyId,
  );

  return result;
}

// ⚠️ ATTENTION: Ce provider charge seulement la première page (50 contacts)
// Pour une liste complète avec pagination infinie, utilisez un InfiniteScrollList
// avec le usecase getContactsUseCaseProvider directement
final contactsProvider = FutureProvider.autoDispose<Map<String, dynamic>>((
  ref,
) async {
  try {
    final usecase = ref.watch(getContactsUseCaseProvider);
    final currentAgencyId = ref.watch(currentAgencyProvider);

    final result = await _fetchAllContacts(usecase, agencyId: currentAgencyId);
    return result;
  } catch (e) {
    rethrow;
  }
});

final contactDetailProvider = FutureProvider.family<Contact, String>((
  ref,
  contactId,
) async {
  final useCase = ref.watch(getContactByIdUseCaseProvider);
  return await useCase(contactId);
});

class ContactFilterParams {
  final String agencyId;
  final ContactRole? role;

  const ContactFilterParams({required this.agencyId, this.role});

  @override
  bool operator ==(Object other) {
    return other is ContactFilterParams &&
        other.agencyId == agencyId &&
        other.role == role;
  }

  @override
  int get hashCode => Object.hash(agencyId, role);
}

final contactsByAgencyAndRoleProvider = FutureProvider.autoDispose
    .family<List<Contact>, ContactFilterParams>((ref, params) async {
      final usecase = ref.watch(getContactsUseCaseProvider);
      final result = await usecase(
        page: 1,
        pageSize: _contactsPageSize,
        agencyId: params.agencyId,
        contactType: params.role != null ? _roleToApiValue(params.role!) : null,
      );
      return result['contacts'] as List<Contact>? ?? [];
    });

String? _roleToApiValue(ContactRole role) {
  switch (role) {
    case ContactRole.owner:
      return 'Owner';
    case ContactRole.buyer:
      return 'Buyer';
    case ContactRole.tenant:
      return 'Tenant';
    case ContactRole.seller:
      return 'Seller';
    case ContactRole.investor:
      return 'Investor';
    case ContactRole.notary:
      return 'Notary';
    case ContactRole.propertyManager:
      return 'PropertyManager';
  }
}

// ============================================================================
// PAGINATION INFINIE pour les contacts
// ============================================================================

class ContactPaginationState {
  final List<Contact> contacts;
  final int totalCount;
  final int currentPage;
  final bool isLoading;
  final bool hasMoreData;
  final String? error;

  const ContactPaginationState({
    required this.contacts,
    required this.totalCount,
    required this.currentPage,
    required this.isLoading,
    required this.hasMoreData,
    this.error,
  });

  ContactPaginationState copyWith({
    List<Contact>? contacts,
    int? totalCount,
    int? currentPage,
    bool? isLoading,
    bool? hasMoreData,
    String? error,
  }) {
    return ContactPaginationState(
      contacts: contacts ?? this.contacts,
      totalCount: totalCount ?? this.totalCount,
      currentPage: currentPage ?? this.currentPage,
      isLoading: isLoading ?? this.isLoading,
      hasMoreData: hasMoreData ?? this.hasMoreData,
      error: error ?? this.error,
    );
  }
}

final contactPaginationProvider =
    NotifierProvider<ContactPaginationNotifier, ContactPaginationState>(
      ContactPaginationNotifier.new,
    );

class ContactPaginationNotifier extends Notifier<ContactPaginationState> {
  static const int _pageSize = 50;

  @override
  ContactPaginationState build() {
    ref.listen(currentAgencyProvider, (previous, next) {
      if (previous != next) {
        reset();
      }
    });

    ref.listen(contactTypeFiltersProvider, (previous, next) {
      if (previous != next) {
        reset();
      }
    });

    // Charger automatiquement la première page au démarrage
    Future.microtask(() => loadFirstPage());

    return const ContactPaginationState(
      contacts: [],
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
      final usecase = ref.read(getContactsUseCaseProvider);
      final currentAgencyId = ref.read(currentAgencyProvider);
      final selectedTypeFilters = ref.read(contactTypeFiltersProvider);

      final result = await _fetchContactsWithTypeFilters(
        usecase: usecase,
        typeFilters: selectedTypeFilters,
        page: 1,
        pageSize: _pageSize,
        agencyId: currentAgencyId,
      );

      final contacts = result['contacts'] as List<Contact>? ?? [];
      final totalCount = result['totalCount'] as int? ?? 0;

      state = ContactPaginationState(
        contacts: contacts,
        totalCount: totalCount,
        currentPage: 1,
        isLoading: false,
        hasMoreData: contacts.length < totalCount,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadNextPage() async {
    if (!state.hasMoreData || state.isLoading) return;

    state = state.copyWith(isLoading: true);

    try {
      final usecase = ref.read(getContactsUseCaseProvider);
      final currentAgencyId = ref.read(currentAgencyProvider);
      final selectedTypeFilters = ref.read(contactTypeFiltersProvider);

      final result = await _fetchContactsWithTypeFilters(
        usecase: usecase,
        typeFilters: selectedTypeFilters,
        page: state.currentPage + 1,
        pageSize: _pageSize,
        agencyId: currentAgencyId,
      );

      final newContacts = result['contacts'] as List<Contact>? ?? [];
      final totalCount = result['totalCount'] as int? ?? 0;

      final mergedById = <String, Contact>{
        for (final contact in state.contacts) contact.id: contact,
      };
      for (final contact in newContacts) {
        mergedById[contact.id] = contact;
      }
      final allContacts = mergedById.values.toList();
      final addedCount = allContacts.length - state.contacts.length;

      state = ContactPaginationState(
        contacts: allContacts,
        totalCount: totalCount,
        currentPage: state.currentPage + 1,
        isLoading: false,
        hasMoreData: addedCount > 0 && allContacts.length < totalCount,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void reset() {
    state = const ContactPaginationState(
      contacts: [],
      totalCount: 0,
      currentPage: 0,
      isLoading: false,
      hasMoreData: true,
    );
    loadFirstPage();
  }
}
