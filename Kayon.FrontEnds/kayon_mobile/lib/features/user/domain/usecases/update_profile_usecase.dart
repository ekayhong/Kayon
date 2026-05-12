/// Update Profile UseCase
library;

import '../../../user/data/repositories/user_repository.dart';
import '../../../user/data/models/user_model.dart';

class UpdateProfileUseCase {
  final UserRepository repository;

  UpdateProfileUseCase(this.repository);

  Future<User> call({
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? avatarUrl,
    String? email,
  }) {
    return repository.updateProfile(
      firstName: firstName,
      lastName: lastName,
      phoneNumber: phoneNumber,
      avatarUrl: avatarUrl,
      email: email,
    );
  }
}
