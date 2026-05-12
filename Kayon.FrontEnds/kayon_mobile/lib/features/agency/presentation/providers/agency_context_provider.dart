import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/address.dart';
import '../../domain/usecases/get_user_agencies_usecase.dart';
import 'agency_providers.dart';

/// Provider pour les agences accessibles par l'utilisateur
final userAgenciesProvider = FutureProvider<List<Agency>>((ref) async {
  final repository = ref.watch(agencyRepositoryProvider);
  final usecase = GetUserAgenciesUsecase(repository);
  return usecase();
});

/// Extension pour rafraîchir les agences
extension RefreshAgencies on WidgetRef {
  /// Force le rafraîchissement des agences depuis l'API
  void refreshAgencies() {
    invalidate(userAgenciesProvider);
  }
}

/// Provider pour l'agence courante sélectionnée
/// null = "Tous" (toutes les agences)
final currentAgencyProvider = NotifierProvider<CurrentAgencyNotifier, String?>(
  CurrentAgencyNotifier.new,
);

class CurrentAgencyNotifier extends Notifier<String?> {
  bool _userSelectionCommitted = false;

  @override
  String? build() {
    // Auto-select only on initial boot when user hasn't made a choice yet.
    ref.listen(userAgenciesProvider, (_, next) {
      next.whenData((agencies) {
        if (!_userSelectionCommitted && agencies.length == 1 && state == null) {
          state = agencies.first.id;
        }
      });
    });
    return null;
  }

  /// Sélectionne une agence spécifique
  void selectAgency(String? agencyId) {
    _userSelectionCommitted = true;
    state = agencyId;
  }

  /// Sélectionne "Tous"
  void selectAll() {
    _userSelectionCommitted = true;
    state = null;
  }

  /// Retourne true si "Tous" est sélectionné
  bool get isAllSelected => state == null;

  /// Retourne true si une agence spécifique est sélectionnée
  bool get hasAgencySelected => state != null;
}

/// Provider pour savoir si les créations sont autorisées
/// Les créations sont désactivées quand "Tous" est sélectionné
final canCreateProvider = Provider<bool>((ref) {
  final currentAgency = ref.watch(currentAgencyProvider);
  return currentAgency != null;
});
