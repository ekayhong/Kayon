import '../../data/models/user_model.dart';
import '../../data/repositories/user_repository.dart';

class CreateUserInAgencyUseCase {
  final UserRepository repository;
  CreateUserInAgencyUseCase(this.repository);

  Future<User> call({
    required String agencyId,
    required String firstName,
    required String lastName,
    required String email,
    String? phoneNumber,
    required Civility civility,
    required UserRole role,
    required bool isActive,
    String? notes,
  }) async {
    return repository.createUserInAgency(
      agencyId: agencyId,
      firstName: firstName,
      lastName: lastName,
      email: email,
      phoneNumber: phoneNumber,
      civility: civility,
      role: role,
      isActive: isActive,
      notes: notes,
    );
  }
}
