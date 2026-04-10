import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../user/data/models/user_model.dart';
import 'agency_providers.dart';

/// Notifier pour les actions CRUD sur les utilisateurs d'une agence.
/// Les méthodes reçoivent l'agencyId en paramètre — pas besoin de family.
class AgencyUsersNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<void> createUser({
    required String agencyId,
    required String firstName,
    required String lastName,
    required String email,
    String? phoneNumber,
    required Civility civility,
    required UserRole role,
    required bool isActive,
  }) async {
    final repo = ref.read(agencyUserRepositoryProvider);
    await repo.createUserInAgency(
      agencyId: agencyId,
      firstName: firstName,
      lastName: lastName,
      email: email,
      phoneNumber: phoneNumber,
      civility: civility,
      role: role,
      isActive: isActive,
    );
  }

  Future<void> updateUser({
    required String id,
    required String firstName,
    required String lastName,
    required String email,
    String? phoneNumber,
    required Civility civility,
    UserRole? role,
    required bool isActive,
  }) async {
    final repo = ref.read(agencyUserRepositoryProvider);
    await repo.updateUserInAgency(
      id: id,
      firstName: firstName,
      lastName: lastName,
      email: email,
      phoneNumber: phoneNumber,
      civility: civility,
      role: role,
      isActive: isActive,
    );
  }

  Future<void> deleteUser(String userId) async {
    final repo = ref.read(agencyUserRepositoryProvider);
    await repo.deleteUser(userId);
  }
}

final agencyUsersNotifierProvider =
    NotifierProvider<AgencyUsersNotifier, void>(AgencyUsersNotifier.new);
